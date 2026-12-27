# KSA 차량 운행정보 DB 자동 백업 (작업 스케줄러가 매일 11:00·23:00 실행)
# - 대시보드 [데이터 백업]과 같은 형식(version 4)으로 저장 → 대시보드 [데이터 복원]으로 그대로 복원 가능
# - 최근 7일치 보관 + 달마다 마지막 백업 1부는 계속 보관. 새 백업이 정상 저장된 경우에만 7일 지난 파일을 지운다(실패하면 기존 파일 유지)
# - 사진 원본(Storage: 영수증·사고·대차): DB에 기록된 경로 중 아직 받지 않은 파일만 내려받아 photos 폴더에 보관(지우지 않음)
# - 저장 위치: 문서\KSA-vehicle-backup
# - 백업이 실패하면 Windows 알림을 띄운다(닫을 때까지 화면에 남음). 유가·공휴일 자동 갱신이 멈췄거나 곧 멈출 것 같을 때도 알린다
param(
  [int]$KeepDays = 7,        # 최근 N일치 보관, 그보다 오래된 DB 백업 파일은 자동 삭제
  [int]$PhotoMinutes = 40,   # 1회 실행당 사진 받기 최대 시간(분). 남은 사진은 다음 실행 때 이어서 받음
  [switch]$TestAlert         # 백업하지 않고 시험 알림만 띄움
)

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Add-Type -AssemblyName System.Net.Http

$ApiKey        = 'AIzaSyAGS2iP6VVLpsdbxGgaE1V5eIu-IHWNrH8'   # 웹앱(index.html)에 이미 공개된 Firebase 웹 키
$DbUrl         = 'https://ksa-vehicle-log-default-rtdb.asia-southeast1.firebasedatabase.app'
$Referer       = 'https://newhead84.github.io/ksa-vehicle-log/'
$LegacyMaxYear = 2026                                         # index.html LEGACY_DATA_MAX_YEAR 와 동일
$Bucket        = 'ksa-vehicle-log.firebasestorage.app'          # index.html FIREBASE_STORAGE_BUCKET 와 동일
$BackupDir     = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'KSA-vehicle-backup'
$TokenFile     = Join-Path $BackupDir '.refresh-token'
$LogFile       = Join-Path $BackupDir 'backup.log'
$FailFlag      = Join-Path $BackupDir 'LAST-BACKUP-FAILED.txt'
$PhotoDir      = Join-Path $BackupDir 'photos'
$PhotoFailFlag = Join-Path $BackupDir 'LAST-PHOTO-BACKUP-FAILED.txt'
$AutoAlertFile = Join-Path $BackupDir '.auto-update-alert'      # 자동 갱신 알림을 마지막으로 띄운 날짜(하루 한 번만)
$RepoFeed      = 'https://github.com/newhead84/ksa-vehicle-log/commits/main.atom'   # GitHub API는 같은 IP를 쓰는 사람이 많으면 시간당 한도(403)에 걸려 공개 커밋 피드를 쓴다
New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null

$Http = New-Object System.Net.Http.HttpClient
$Http.Timeout = [TimeSpan]::FromSeconds(120)
$Http.DefaultRequestHeaders.Referrer = [Uri]$Referer
$Http.DefaultRequestHeaders.UserAgent.ParseAdd('ksa-db-backup')   # GitHub는 User-Agent가 없으면 거부할 수 있음

function Write-Log([string]$msg) {
  $line = '{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $msg
  Add-Content -Path $LogFile -Value $line -Encoding UTF8
  Write-Host $line   # Write-Output을 쓰면 함수 반환값(토큰)에 섞이므로 화면 출력만
}

# Windows 알림. 닫을 때까지 화면에 남고, 놓쳐도 알림 센터에 남는다. 알림을 띄울 수 없으면 메시지 창(시간이 지나면 닫힘)으로 대신한다
function Show-Alert([string]$title, [string]$body) {
  Write-Log ('알림: {0} / {1}' -f $title, $body)
  try {
    [void][Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
    [void][Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom, ContentType = WindowsRuntime]
    $xml = New-Object Windows.Data.Xml.Dom.XmlDocument
    $xml.LoadXml(('<toast scenario="reminder"><visual><binding template="ToastGeneric"><text>{0}</text><text>{1}</text></binding></visual><actions><action content="백업 폴더 열기" activationType="protocol" arguments="{2}"/><action content="닫기" activationType="system" arguments="dismiss"/></actions></toast>' -f
      [Security.SecurityElement]::Escape($title), [Security.SecurityElement]::Escape($body), [Security.SecurityElement]::Escape(([Uri]$BackupDir).AbsoluteUri)))
    $appId = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
    $notifier = [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($appId)
    $setting = [string]$notifier.Setting   # 이 PC에서 처음 띄울 때는 빈 값(0x80070490)이다. 꺼졌다고 분명히 나올 때만 메시지 창으로 넘긴다
    if ($setting -and $setting -ne 'Enabled') { throw ('Windows 알림이 꺼져 있음: ' + $setting) }
    $notifier.Show((New-Object Windows.UI.Notifications.ToastNotification($xml)))
  } catch {
    Write-Log ('Windows 알림을 띄우지 못해 메시지 창으로 대신합니다: ' + $_.Exception.Message)
    try { [void](New-Object -ComObject WScript.Shell).Popup($body, 600, $title, 0x1030) } catch { Write-Log ('메시지 창도 띄우지 못했습니다: ' + $_.Exception.Message) }
  }
}

function Read-Response($resp) {
  $text = $resp.Content.ReadAsStringAsync().GetAwaiter().GetResult()
  if (-not $resp.IsSuccessStatusCode) { throw ('HTTP {0}: {1}' -f [int]$resp.StatusCode, $text) }
  return $text
}

function Http-Get([string]$url) { return Read-Response ($Http.GetAsync($url).GetAwaiter().GetResult()) }

function Http-Post([string]$url, [string]$body, [string]$type) {
  $content = New-Object System.Net.Http.StringContent($body, [Text.Encoding]::UTF8, $type)
  return Read-Response ($Http.PostAsync($url, $content).GetAwaiter().GetResult())
}

# PC를 막 켠 뒤에는 인터넷이 늦게 붙을 수 있어, 서버에 닿을 때까지 최대 10분 기다린다(헛알림 방지)
function Wait-Network {
  $until = (Get-Date).AddMinutes(10)
  while ($true) {
    try { [void]$Http.GetAsync("$DbUrl/fuel-price.json").GetAwaiter().GetResult(); return } catch { if ((Get-Date) -ge $until) { return } }
    Start-Sleep -Seconds 20
  }
}

# GitHub 예약 작업(유가·공휴일 자동 갱신) 점검. 공개 저장소는 60일 동안 변경이 없으면 예약 작업이 꺼진다. 반환: 알릴 문구(없으면 '')
function Get-AutoUpdateWarning {
  $updated = [string](Http-Get "$DbUrl/fuel-price.json" | ConvertFrom-Json).updatedAt
  if ($updated -match '^\d{4}-\d{2}-\d{2}') {
    $days = [int]((Get-Date).Date - [datetime]::ParseExact($Matches[0], 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)).TotalDays
    if ($days -gt 3) { return "유가·공휴일 자동 갱신이 ${days}일째 멈춰 있습니다. GitHub 저장소의 Actions 화면에서 두 작업을 확인하고, 꺼져 있으면 Enable workflow를 눌러 주세요." }
  }
  if ((Http-Get $RepoFeed) -notmatch '<updated>([^<]+)</updated>') { throw 'GitHub 커밋 피드에서 날짜를 찾지 못했습니다' }
  $pushed = $Matches[1]   # 가장 최근 커밋 시각
  $idle = [int][math]::Floor(((Get-Date).ToUniversalTime() - ([datetime]$pushed).ToUniversalTime()).TotalDays)
  if ($idle -ge 50) { return "GitHub 저장소가 ${idle}일 동안 바뀌지 않았습니다. 60일이 되면 유가·공휴일 자동 갱신이 꺼집니다. 그 전에 Claude에게 차량관리 정기 점검을 맡겨 주세요." }
  return ''
}

# 읽기 권한용 토큰. 익명 로그인 계정 1개를 만들어 두고 다음부터는 갱신만 한다(계정이 매일 늘지 않도록).
function Get-IdToken {
  if (Test-Path $TokenFile) {
    try {
      $rt = (Get-Content $TokenFile -Raw).Trim()
      $r = Http-Post "https://securetoken.googleapis.com/v1/token?key=$ApiKey" ('grant_type=refresh_token&refresh_token=' + [Uri]::EscapeDataString($rt)) 'application/x-www-form-urlencoded' | ConvertFrom-Json
      Set-Content -Path $TokenFile -Value $r.refresh_token -Encoding ASCII
      return $r.id_token
    } catch {
      Write-Log ('토큰 갱신 실패, 새로 발급합니다: ' + $_.Exception.Message)
    }
  }
  $r = Http-Post "https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=$ApiKey" '{"returnSecureToken":true}' 'application/json' | ConvertFrom-Json
  Set-Content -Path $TokenFile -Value $r.refreshToken -Encoding ASCII
  return $r.idToken
}

# DB 백업 데이터를 훑어 사진 경로마다 차량번호를 찾는다
#  - vehicles/{차량번호}/... 아래 → 그 차량번호 / plate 필드가 있는 항목 → plate / 사고(ourVehicle.plate) → 그 차량번호
function Add-PhotoPath([string]$s, [string]$plate) {
  if ($s -match '^(receipts|daecha-photos|accidents)/' -and -not $PhotoMap.ContainsKey($s)) { $PhotoMap[$s] = $plate }
}
function Find-Photos($o, [string]$plate, [string]$parentKey) {
  if ($o -is [System.Collections.IDictionary]) {
    $p = $plate
    if ($o.ContainsKey('plate') -and ($o['plate'] -is [string]) -and $o['plate']) { $p = $o['plate'] }
    elseif ($o.ContainsKey('ourVehicle') -and ($o['ourVehicle'] -is [System.Collections.IDictionary]) -and $o['ourVehicle']['plate']) { $p = [string]$o['ourVehicle']['plate'] }
    foreach ($k in @($o.Keys)) {
      $v = $o[$k]
      $cp = $p; if ($parentKey -eq 'vehicles') { $cp = [string]$k }
      if ($v -is [string]) { Add-PhotoPath $v $cp }
      elseif (($v -is [System.Collections.IDictionary]) -or ($v -is [System.Collections.IList])) { Find-Photos $v $cp ([string]$k) }
    }
  } elseif ($o -is [System.Collections.IList]) {
    foreach ($v in $o) {
      if ($v -is [string]) { Add-PhotoPath $v $plate }
      elseif (($v -is [System.Collections.IDictionary]) -or ($v -is [System.Collections.IList])) { Find-Photos $v $plate '' }
    }
  }
}
if ($TestAlert) {
  Show-Alert '차량관리 백업 알림 시험' '이 알림이 보이면 정상입니다. 백업이 실패하면 이렇게 알려 드립니다.'
  $Http.Dispose()
  exit 0
}
$exitCode = 0
$alerts = New-Object System.Collections.Generic.List[object]   # 알림은 모든 처리가 끝난 뒤 띄운다
$photoFailedBefore = Test-Path $PhotoFailFlag
try {
  Wait-Network
  $idToken = Get-IdToken
  $auth = [Uri]::EscapeDataString($idToken)

  $main = Http-Get "$DbUrl/fleet-data.json?auth=$auth"
  if ($main -notmatch '"vehicles"') { throw '메인 데이터(fleet-data)에 차량 정보가 없습니다. 기존 백업을 유지합니다.' }

  # 2027년 이후 연도별 노드(있는 연도만)
  $yearParts = @()
  for ($y = $LegacyMaxYear + 1; $y -le (Get-Date).Year; $y++) {
    $yd = Http-Get "$DbUrl/fleet-data-$y.json?auth=$auth"
    if ($yd -and $yd.Trim() -ne 'null' -and $yd -match '"vehicles"') { $yearParts += ('"{0}":{1}' -f $y, $yd) }
  }

  $exportedAt = (Get-Date).ToUniversalTime().ToString("yyyy-MM-dd'T'HH':'mm':'ss'.'fff'Z'", [Globalization.CultureInfo]::InvariantCulture)
  $out = '{"version":4,"exportedAt":"' + $exportedAt + '","source":"auto-backup","fleetData":' + $main + ',"yearData":{' + ($yearParts -join ',') + '}}'

  $file = Join-Path $BackupDir ('ksa-vehicle-backup_{0}.json' -f (Get-Date -Format 'yyyy-MM-dd_HHmm'))
  $tmp  = "$file.tmp"
  [IO.File]::WriteAllText($tmp, $out, (New-Object Text.UTF8Encoding($false)))
  if ((Get-Item $tmp).Length -lt 1000) { Remove-Item $tmp -Force; throw '백업 파일 크기가 비정상적으로 작습니다. 기존 백업을 유지합니다.' }
  Move-Item -Force $tmp $file

  # 새 백업 저장이 끝난 뒤에만 오래된 백업 정리 (파일명 날짜 기준 $KeepDays일 지난 파일 삭제, 방금 만든 파일은 항상 유지)
  # 월말 보존: 달마다 그 달의 마지막 백업 1부는 기간이 지나도 지우지 않는다(장기 보관, 한 부 약 2MB)
  $cutoff = (Get-Date).Date.AddDays(-($KeepDays - 1))
  $nameRx = '^ksa-vehicle-backup_(\d{4}-\d{2}-\d{2})(_\d{4})?\.json$'
  $all = @(Get-ChildItem $BackupDir -File -Filter 'ksa-vehicle-backup_*.json' | Where-Object { $_.Name -match $nameRx })
  $monthEnd = @{}   # 'yyyy-MM' -> 그 달의 마지막 파일 이름(파일명이 시간순으로 정렬됨)
  foreach ($f in $all) {
    $m = $f.Name.Substring(19, 7)
    if (-not $monthEnd.ContainsKey($m) -or [string]::CompareOrdinal($f.Name, $monthEnd[$m]) -gt 0) { $monthEnd[$m] = $f.Name }
  }
  $old = @($all | Where-Object {
    $_.FullName -ne $file -and $_.Name -match $nameRx -and
    $monthEnd[$_.Name.Substring(19, 7)] -ne $_.Name -and
    [datetime]::ParseExact($Matches[1], 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture) -lt $cutoff
  })
  foreach ($f in $old) { Remove-Item $f.FullName -Force }

  if (Test-Path $FailFlag) { Remove-Item $FailFlag -Force }
  Write-Log ('백업 성공: {0} ({1} KB), 연도별 노드 {2}개, 이전 백업 {3}개 삭제' -f (Split-Path $file -Leaf), [math]::Round((Get-Item $file).Length / 1KB), $yearParts.Count, $old.Count)

  # ── 사진 원본 백업 (DB 백업이 저장된 뒤 별도 진행 — 여기서 실패해도 DB 백업은 유지)
  # 저장 이름: photos\{구분}\{차량번호}_{원래 파일명}.jpg (사고사진은 {차량번호}_{사고ID}_{번호}.jpg)
  # 원본 Storage 경로와의 대응표: photos\index.csv
  try {
    $PhotoMap = New-Object 'System.Collections.Generic.Dictionary[string,string]'   # Storage 경로 -> 차량번호
    Add-Type -AssemblyName System.Web.Extensions
    $ser = New-Object System.Web.Script.Serialization.JavaScriptSerializer
    $ser.MaxJsonLength = [int]::MaxValue
    $ser.RecursionLimit = 1000
    Find-Photos ($ser.DeserializeObject($out)) '차량미상' ''
    $got = 0; $moved = 0; $have = 0; $missing = 0; $fail = 0; $later = 0
    $csv = New-Object System.Collections.Generic.List[string]
    $csv.Add('차량번호,구분,파일명,원본경로(Storage)')
    $deadline = (Get-Date).AddMinutes($PhotoMinutes)
    foreach ($p in $PhotoMap.Keys) {
      if ($p -match '\.\.|[<>:|?*\\]') { $missing++; Write-Log ('사진 경로 형식 오류로 건너뜀: ' + $p); continue }   # 폴더 밖 저장·잘못된 파일명 방지
      $plate = $PhotoMap[$p] -replace '[\\/:*?"<>|\s]', ''
      if (-not $plate) { $plate = '차량미상' }
      $cat  = $p.Split('/')[0]
      $name = $plate + '_' + ($p.Substring($cat.Length + 1) -replace '/', '_')
      $local = Join-Path (Join-Path $PhotoDir $cat) $name
      $csv.Add(('"{0}","{1}","{2}","{3}"' -f $plate, $cat, $name, $p))
      $fi = New-Object IO.FileInfo($local)
      if ($fi.Exists -and $fi.Length -gt 0) { $have++; continue }
      # 이전 방식(원래 경로 그대로)으로 받아 둔 파일이 있으면 다시 받지 않고 새 이름으로 옮김
      $oldLocal = Join-Path $PhotoDir ($p -replace '/', '\')
      $ofi = New-Object IO.FileInfo($oldLocal)
      if ($ofi.Exists -and $ofi.Length -gt 0) {
        try {
          [void][IO.Directory]::CreateDirectory($fi.DirectoryName)
          if ($fi.Exists) { [IO.File]::Delete($local) }
          [IO.File]::Move($oldLocal, $local)
          $moved++; continue
        } catch { Write-Log ('사진 이름 변경 실패, 다시 받습니다: {0} ({1})' -f $p, $_.Exception.Message) }
      }
      if ((Get-Date) -gt $deadline) { $later++; continue }
      try {
        $req = New-Object System.Net.Http.HttpRequestMessage([System.Net.Http.HttpMethod]::Get, ('https://firebasestorage.googleapis.com/v0/b/{0}/o/{1}?alt=media' -f $Bucket, [Uri]::EscapeDataString($p)))
        [void]$req.Headers.TryAddWithoutValidation('Authorization', ('Firebase ' + $idToken))
        $resp = $Http.SendAsync($req).GetAwaiter().GetResult()
        try {
          if ([int]$resp.StatusCode -eq 404) {
            $missing++
          } elseif (-not $resp.IsSuccessStatusCode) {
            throw ('HTTP {0}' -f [int]$resp.StatusCode)
          } else {
            $bytes = $resp.Content.ReadAsByteArrayAsync().GetAwaiter().GetResult()
            if ($bytes.Length -eq 0) { throw '빈 파일' }
            [void][IO.Directory]::CreateDirectory($fi.DirectoryName)
            $ptmp = $local + '.tmp'
            [IO.File]::WriteAllBytes($ptmp, $bytes)
            if ([IO.File]::Exists($local)) { [IO.File]::Delete($local) }
            [IO.File]::Move($ptmp, $local)
            $got++
          }
        } finally { $resp.Dispose(); $req.Dispose() }
      } catch {
        $fail++
        if ($fail -le 5) { Write-Log ('사진 받기 실패: {0} ({1})' -f $p, $_.Exception.Message) }
      }
    }
    # 대응표 저장(엑셀에서 바로 열리도록 UTF-8 BOM), 이름 변경 후 비어 버린 이전 폴더 정리
    [IO.File]::WriteAllLines((Join-Path $PhotoDir 'index.csv'), $csv, (New-Object Text.UTF8Encoding($true)))
    Get-ChildItem -LiteralPath $PhotoDir -Directory -Recurse | Sort-Object { $_.FullName.Length } -Descending | ForEach-Object {
      if (-not (Get-ChildItem -LiteralPath $_.FullName -Force | Select-Object -First 1)) { Remove-Item -LiteralPath $_.FullName -Force }
    }
    Write-Log ('사진 백업: 새로 받음 {0}, 이름 변경 {1}, 이미 있음 {2}, 서버에 없음·건너뜀 {3}, 실패 {4}, 다음 실행으로 넘김 {5} (총 {6}건)' -f $got, $moved, $have, $missing, $fail, $later, $PhotoMap.Count)
    if ($fail -gt 0) {
      Set-Content -Path $PhotoFailFlag -Value ((Get-Date -Format 'yyyy-MM-dd HH:mm') + "`r`n사진 원본 $fail 건을 받지 못했습니다(다음 실행 때 다시 시도). 자세한 내용은 backup.log 참고") -Encoding UTF8
    } elseif (Test-Path $PhotoFailFlag) { Remove-Item $PhotoFailFlag -Force }
  } catch {
    Write-Log ('사진 백업 오류(DB 백업은 정상 저장됨): ' + $_.Exception.Message)
    Set-Content -Path $PhotoFailFlag -Value ((Get-Date -Format 'yyyy-MM-dd HH:mm') + "`r`n사진 백업 오류: " + $_.Exception.Message) -Encoding UTF8
  }
  # 사진은 다음 실행 때 다시 받으므로 두 번 이어서 실패했을 때만 알린다
  if ($photoFailedBefore -and (Test-Path $PhotoFailFlag)) {
    $alerts.Add(@('차량관리 사진 백업 실패', '사진 백업이 두 번 이상 이어서 실패했습니다. 운행기록 백업은 정상입니다. Claude에게 확인을 맡겨 주세요.'))
  }

  # 자동 갱신 점검(하루 한 번만 알림). 점검에 실패해도 백업 결과에는 영향 없음
  try {
    $warn = Get-AutoUpdateWarning
    $todayText = Get-Date -Format 'yyyy-MM-dd'
    if ($warn -and -not ((Test-Path $AutoAlertFile) -and ([string](Get-Content $AutoAlertFile -Raw)).Trim() -eq $todayText)) {
      $alerts.Add(@('차량관리 자동 갱신 확인 필요', $warn))
      Set-Content -Path $AutoAlertFile -Value $todayText -Encoding ASCII
    }
  } catch { Write-Log ('자동 갱신 점검을 하지 못했습니다: ' + $_.Exception.Message) }
} catch {
  $exitCode = 1
  $msg = '백업 실패: ' + $_.Exception.Message + ' (기존 백업 파일은 그대로 유지)'
  Write-Log $msg
  Set-Content -Path $FailFlag -Value ((Get-Date -Format 'yyyy-MM-dd HH:mm') + "`r`n" + $msg + "`r`n자세한 내용은 backup.log 참고") -Encoding UTF8
  $last = Get-ChildItem $BackupDir -File -Filter 'ksa-vehicle-backup_*.json' | Sort-Object Name | Select-Object -Last 1
  $lastText = if ($last) { '마지막 정상 백업: ' + $last.LastWriteTime.ToString('yyyy-MM-dd HH:mm') } else { '저장된 백업이 없습니다' }
  $alerts.Add(@('차량관리 백업 실패', ($lastText + '. 다음 예정 시각에 다시 시도합니다. 계속 실패하면 Claude에게 알려 주세요.')))
} finally {
  $Http.Dispose()
  $lines = @(Get-Content $LogFile -Encoding UTF8)
  if ($lines.Count -gt 300) { $lines | Select-Object -Last 300 | Set-Content $LogFile -Encoding UTF8 }
}
foreach ($a in $alerts) { Show-Alert $a[0] $a[1] }
exit $exitCode
