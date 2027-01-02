# CHANGELOG

KSA 업무용 차량 운행정보 관리 시스템 (`index.html`) 변경 이력.

형식: 각 항목은 `요청내용 요약 | 변경: 함수/영역`

## 2027-01-02

- 광역본부 시범운영 사업장명: 경기→수도권광역본부(경기), 인천→수도권광역본부(인천), 전남광주제주→호남제주광역본부(전남광주제주), 전북→호남제주광역본부(전북). 2027-01-01 기록부터 적용, 2026년 기록은 당시 이름. DB와 QR 주소는 그대로 | 변경: ORG_NEW_NAME, orgNameOn(), branchShortLabel(), REGION_GROUPS
- 지역별 열람URL에 수도권광역본부·호남제주광역본부 통합 링크 추가(화면은 사업장별 구분). 기존 개별 링크와 주소는 유지 | 변경: REGION_WIDE_TOKENS, openRegionUrlModal()
- 긴 이름이 잘리지 않게 사업장별 비교차트 라벨 폭과 휴대폰 지역현황 표 줄바꿈 조정 | 변경: renderMonthlyCompareChart 라벨, .region-table

## 2026-12-27

- 내 제출기록 수정: 실제로 바뀐 기록과 칸만 저장. 전에는 한 건만 고쳐도 조회된 모든 기록과 사고 이력을 화면 값으로 다시 저장해, 그 사이 관리자가 고친 내용이 옛값으로 돌아갈 수 있었음
  - 고친 기록이 그 사이 수정·삭제됐거나, 다음 운행이 입력돼 거리를 고칠 수 없게 됐으면 저장하지 않고 안내(전에는 건너뛰고 "수정 완료"로 표시)
  - 여러 차량 중 일부만 저장되면 저장된 건수를 알리고, 다시 누르면 남은 건만 저장. 저장 뒤 다시 조회하지 않고 이어서 고칠 수 있음. 바뀐 내용이 없으면 저장하지 않음
  - 같은 내용으로 두 번 입력된 기록 중 하나가 그 사이 삭제·수정됐으면 저장하지 않음(다른 기록을 고치는 것 방지), 저장하는 동안 입력 잠금, 이미 영수증이 등록된 기록에 새 영수증을 붙이면 안내
  - 변경: saveUserEdits(), loadUserEditable(), ueValues()·ueSetBaseline()·ueRowEdits() 신규, tripOfRow()·sameKeyTrips()·tripNthOf()
- PC 자동 백업: 백업이 실패하면 Windows 알림. 유가·공휴일 자동 갱신이 멈췄거나 저장소 60일 무변경으로 곧 꺼질 때도 알림 | 변경: tools/db-backup/ksa-db-backup.ps1, README

## 2026-12-25

- 코드 검토 반영: 재배치 예정일을 이미 반영된 재배치보다 앞 날짜로 당기는 것을 막음(현재 소속이 옛 이동으로 바뀌는 문제), 대여료 이력은 기록한 순서로 거슬러 계산(미래 계약을 먼저 올린 뒤 금액만 정정하면 지난 달 금액이 틀리던 문제), 사고 이력 검색에 접수자 새 사업장명 포함, 중복 입력된 기록은 고친 행만 저장, 일괄 이동 중 창을 닫아도 실패 차량 안내, 고치지 않은 행은 저장 전 검증에서 제외 | 변경: saveBranchHistoryDate(), feeForMonth(), renderAccidentHistory(), saveTripEdits(), saveBulkMove(), tripOfRow() 신규
- 2027-01-01부터 새 사업장명 사용: DT센터→본사, 퓨처캠→강남에듀센터, 경기강원→경기, 충북→충북강원, 광주전남제주→전남광주제주 지역본부. 강원지부는 이름을 유지하고 충북강원지역본부 소속으로 바뀜(정렬·지역별 열람 링크). 저장된 데이터는 고치지 않고 날짜에 맞는 이름으로 표시해 2026년 기록은 당시 이름으로 남음. 시행일이 되면 자동으로 바뀌며 QR·열람 링크 주소는 그대로 | 변경: orgNameOn()·orgNameNow()·orgKey()·sameOrg()·orgMatches()·orgOptionLabel()·syncVehicleOrg() 신규, ORG_ORDER, REGION_GROUPS, applyRegistryDefaults(), refreshVehicleFromStorage()
- 지난 실적은 당시 사업장으로 표시: 월별 가동율 표·비교차트·지역구분별 가동현황·엑셀은 그해 말(올해는 오늘) 소속, 운행기록·개인사용·출퇴근·대차·과태료는 해당 일자 소속 | 변경: branchOnDate(), branchForYear() 신규, renderMonthly(), renderMonthlyCompareChart(), renderRegionSummary(), personalUseTrips(), commuteUseTrips(), daeChaUsagePeriods(), exportToExcel()
- 재배치: 저장에 실패하면 소속과 이력을 모두 되돌려 다시 시도할 수 있음. 시행일이 미래면 이력에 예정(`branchHistory[].scheduled`)으로만 남고 시행일부터 바뀜 | 변경: pushBranchReassignment(), changeBranch(), saveBranchHistoryDate(), saveBranchReassignment()·applyScheduledMoves() 신규
- 사업장 일괄 이동: 여러 차량을 같은 사업장·시행일·사유로 한 번에 재배치. 실패한 차량만 다시 저장할 수 있음 | 변경: openBulkMoveModal()·saveBulkMove() 신규
- 지역구분별 가동현황·운행자별 현황·주사용자에 연도 선택 추가(기본은 올해, 전체 누적 선택 가능) | 변경: renderRegionSummary(), driverSummaryMap(), topDriversForPlate(), syncSummaryYearSelects()·setSummaryYear() 신규
- 관리자 운행기록 수정: 실제로 바뀐 칸만 저장. 전에는 한 건만 고쳐도 표의 모든 행을 화면 값으로 다시 저장해, 그 사이 운행자가 고친 행선지·주유비가 옛값으로 돌아갈 수 있었음. 고친 기록이 그 사이 수정·삭제됐으면 저장하지 않고 안내. 수정 시각(lastEditedAt)도 바뀐 기록에만 남음 | 변경: saveTripEdits(), adminRowEdits() 신규
- 대시보드 상단 총대여료·관리 차량 수에서 운용중지(반납) 차량 제외 | 변경: renderStats()
- 기간 보고서 대여료: 계약 갱신 이력이 있으면 적용 시작일 전에 끝난 달은 갱신 전 금액으로 계산(계약시작일이 바뀌었으면 새 계약시작일, 금액만 바뀌었으면 반영일 기준) | 변경: feeForMonth() 신규, buildPeriodReport()
- 운행기록 삭제 후 삭제 내역 보관이 실패하면 2회 더 시도하고, 그래도 안 되면 내용을 알림창으로 표시 | 변경: archiveDeletedTrip(), deleteTrip()
- 2028년 수기 공휴일에 7/17 제헌절, 10/5 추석 대체공휴일 추가 | 변경: KR_HOLIDAYS, KR_HOLIDAY_NAMES
- 기간 보고서 집계 보정(저장 데이터·필드 변경 없음)
  - 운용중지(반납) 차량은 반납 뒤 달의 대여료를 더하지 않음. 반납일은 저장하지 않으므로 교체 차량 개시 전날과 마지막 기록일 중 늦은 날이 있는 달까지로 계산. 운용 시작(차량개시일, 없으면 계약시작일, 없으면 첫 기록) 전 기간의 보고서에도 넣지 않음
  - 재배치 차량은 재배치 이력의 날짜로 당시 사업장에 집계(운행 건수·거리·주유비·사고는 해당 일자, 가동율·대여료는 월말 소속). 이력이 없으면 기록에 저장된 당시 소속
  - 재배치 차량은 양쪽 사업장 대수에 나오고, 합계의 차량 수와 평균 가동율은 1대로 계산
  - 변경: buildPeriodReport(), branchOnDate()·retiredLastDate()·retiredFirstDate() 신규, 보고서 화면·인쇄 기준 문구
- 2027년 수기 공휴일 목록에 대체공휴일 5/3(노동절)·7/19(제헌절)·10/11(한글날)·12/27(성탄절)과 5/1 노동절·7/17 제헌절 추가 | 변경: KR_HOLIDAYS, KR_HOLIDAY_NAMES

## 2026-12-07

- 데이터 복원 안전장치(복원은 DB 전체를 덮어씀)
  - [복원 실행]을 누르면 먼저 지금 서버 데이터(메인 + 2027년 이후 연도 노드)를 `차량관리_복원전백업_날짜_시각.json`으로 내려받는다. 받기에 실패하면 복원하지 않는다
  - 최종 확인 창에 복원 파일의 백업 시점, 운행기록 지금 건수 → 복원 후 건수, 사라지는 운행기록·사고·과태료 수, 이전 내용으로 돌아가는 수정 기록 수를 보여 준다(같은 기록 판정: 차량·제출시각, 제출시각 없는 옛 기록은 운행일·거리)
  - 확인 창을 보는 사이 다른 사용자가 저장했으면(ETag가 바뀜) 복원하지 않고 다시 백업·확인하게 함. ETag를 못 받는 환경이면 복원 중단. 쓰기는 노드마다 조건부(if-match), 중간에 멈추면 이미 쓴 노드(응답이 끊긴 노드 포함)를 복원 전 값으로 되돌림. 되돌리기는 노드마다 지금 값이 복원한 값 그대로일 때만 조건부로 하고, 그 사이 다른 사용자가 저장한 노드는 덮지 않음(못 되돌린 노드는 이름을 알리고 복원 전 백업 파일로 다시 복원하라고 안내). 실패해도 고른 파일은 남아 [복원 실행]을 다시 누를 수 있음
  - 복원 전 백업 파일에는 서버에 없던 대상 연도를 null로 기록해, 그 파일로 되돌리면 복원이 만든 연도 노드까지 지워짐
  - 백업 받는 중에 취소하거나 다른 파일을 고르면 이전 복원은 멈춤
  - 복원 파일 확인 띠에도 백업 시점 표시
  - 변경: confirmRestore(), showRestoreConfirm(), restoreData(), formatBackupTime()·restoreTripKey()·restoreTripMap()·computeRestoreDiff()·fetchCurrentForRestore()·restoreTargetsChanged()·downloadJsonFile() 신규
- 2027 연도 분할 사전 점검: 연도 노드(fleet-data-{연도}) 읽기 실패를 빈 연도로 넘기던 곳 두 군데를 오류로 바꿈(화면·집계에서 그 해 기록이 조용히 빠지거나, 그 해가 빠진 백업이 "백업 완료"로 남는 것 방지). 2026년에는 연도 노드를 읽지 않으므로 지금 동작은 같음. 읽기에 실패한 연도는 "불러온 연도"로 표시하지 않아 다음에 다시 읽고, 월별 가동률 등에서 연도를 바꿨다가 실패하면 경고 띠로 알림 | 변경: fetchMergedFleetData(), backupData()
- PC 자동 백업: 7일 보관에 더해 달마다 그 달의 마지막 백업 1부는 지우지 않음(파일만 대상, 스케줄러 변경 없음) | 변경: tools/db-backup/ksa-db-backup.ps1, README

## 2026-12-04

- 여러 날 운행이면 1,000km 이상이라 제출이 막히던 문제 수정(실서비스 신고: 3일 운행 1,458km)
  - 주행거리 기준을 하루 1,000km × 운행일수(시작일~종료일 달력 일수, 양 끝 포함)로 바꿈. 3일 운행이면 3,000km 이상일 때만 확인
  - 기준을 넘는 주행거리와 150,000원 이상 주유비는 저장을 막지 않고 "입력값 확인" 창을 띄움. "계속 진행"이면 저장, "다시 확인"이면 해당 칸으로 이동
  - 사용자 제출·관리자 수정·내 제출기록 수정 세 곳을 같은 함수로 맞춤. 수정 화면은 저장된 값에서 바뀐 행만 확인(이미 확인하고 저장한 큰 값 때문에 매번 창이 뜨지 않게)
  - 종료거리 ≤ 시작거리, 날짜 오류 등 분명한 오류는 지금처럼 막음. 저장 경로·필드는 그대로
  - 변경: tripDayCount()·tripLargeValueNotes()·largeTripConfirmItems()·confirmLargeTripValues() 신규, submitDirectInput(), saveTripEdits(), saveUserEdits(), 기준값 주석

## 2026-12-03

- 차량 선택 시 "이전 운행" 안내 박스 개선
  - 맨 위 줄에 이전 운행일 표시("이전 운행일: 12/02(수)", 오늘이면 "오늘", 다른 해면 연도까지). 글자 크기·색은 "이전 종료거리" 줄과 같게. 가장 최근 운행기록의 `isoDate`·`dateTo`를 읽기만 함(데이터 변경 없음)
  - 가장 최근 운행 한 건이 여러 날이면 "이전 운행기간: 11/30(월)~12/02(수)"(시작 `isoDate`, 끝 `dateTo`)
  - 이전 행선지는 40자 자르기 대신 기본 1줄 말줄임, 실제로 1줄을 넘을 때만 "펼치기/접기" 버튼 표시(화면 폭이 바뀌면 다시 판단)
  - 두 곳(차량 선택·QR 진입)에 따로 있던 박스 그리기 코드를 하나로 합침
  - 변경: getLastTripMeta(), renderLastOdoHint()·formatPrevTripDate()·formatPrevTripPeriod()·updateLastDestToggle()·toggleLastDest() 신규, onVehicleSelect(), onVehicleSelectAsync(), .last-odo-hint 관련 CSS

## 2026-11-16

- 늦은입력 겹침에 관리자 "확인완료" 추가: 처리 대기 상세 목록 버튼 → 해당 차량 재조회·같은 기록 확인 후 `lateEntryCheckedAt`(신규 필드)만 기록, 이후 처리 대기에서 제외. `lateEntryConflict`·`lateEntryConflictWith`는 이력으로 유지 | 변경: ackLateEntry(), pendingSummaryDetails(), renderPendingSummary()
- 개인사용 점검 시작일을 2026-11-01로 변경(11월 이전 건은 시스템 정상화 이전 건이라 처리 대기·개인사용 요약 카드·문제건 목록에서 제외, 전체보기·이름 검색으로는 계속 조회) | 변경: PERSONAL_MONITORING_SINCE
- 개인사용 영수증 "일자부적격/일자확인필요" 오판정 재발 방지
  - 영수증을 먼저 첨부하고 운행 시작일을 나중에 바꾸면, OCR 재호출 없이 읽어 둔 날짜(영수증별)로 일자 판정을 다시 함(운행 입력·내 제출기록 수정). 주유비 입력란은 건드리지 않음
  - 저장된 기록의 시작일을 바꿀 때(관리자 수정·내 제출기록 수정) 저장된 읽은 날짜로 일자 판정 재계산(관리자 첨부·날짜 못 읽은 건 제외)
  - 관리자 개인사용 목록 증빙 칸에 OCR이 읽은 날짜 표시("날짜 못 읽음" 포함)
  - 관리자 "🔁 다시 판정" 버튼(운전자 첨부 증빙만): 원본을 다시 OCR해 금액·일자·유형 판정 갱신. 저장 직전 해당 차량만 재조회해 같은 기록·증빙인지 확인 후 판정 필드만 변경, 이전 판정은 receiptRejudge(신규 필드)에 보관. 인식 실패 시 저장 안 함
  - 변경: rejudgeReceiptEntryDates(), rejudgeSavedReceiptDate(), analyzeReceiptEntry(), applyReceiptAggregate(), ueApplyReceiptAggregate(), onDateRangeChange(), autoFormatUeDate(), receiptStatusBadgeHtml(), adminRejudgeReceiptBtnHtml(), adminRejudgeReceipt()

## 2026-11-13

- 개인사용 영수증 OCR 인식률 개선(실제 첨부 영수증 50장 분석 반영)
  - 사진 1장에 영수증 여러 장: Vision 단어 위치로 영수증 사이 빈 띠를 찾아 분리 후 장별 판정·금액 합산(최대 4장). 양쪽 모두 사업자표시+금액 1종류·승인번호 불일치일 때만 분리, 아니면 기존처럼 1장 처리. 첨부 목록에 "한 사진에 영수증 N장 인식: a + b" 표시
  - 카드 승인 문자("50,000원 일시불", "08/31 07:19" → 운행일 기준 연도 보정, "누적" 금액 제외)·카드/페이/은행 앱 캡처("금액: ₩90,000", "거래금액", "거래일") 인식
  - 선승인(취소)·공급가·부가세·포인트 줄 금액 제외("선승인 149,900(취소) / 실승인 87,000" → 87,000), "결제총액", 띄어 인쇄된 "합 계" 인식
  - 날짜: 사업자번호(114-03-31588)를 날짜로 오인식하던 문제, "2026년10월21일" 형식, "일시불"·쿠폰 유효기간 오인식 수정
  - 주유영수증 판정: "휘발유", "주유금액", 정유사 상호(GS칼텍스·SK에너지·S-OIL·현대오일뱅크·EX-OIL·알뜰) 추가
  - 변경: parseReceiptAmount(), parseReceiptDate(refDate 인자 추가), isFuelReceiptText(), splitReceiptRegions()·ocrWordsFromAnnotation()·ocrWordsToText()·receiptRegionInfo() 신규, callVisionOcr()(annotation 반환), analyzeReceiptEntry(), receiptEntriesHtml()
- 자동 백업을 매일 11:00·23:00 두 번 실행으로 변경(파일명에 시각 추가 `_YYYY-MM-DD_HHmm`, 7일치 보관 기준 동일·기존 날짜형 파일도 정리 대상), 실행 제한 10분→1시간
  - 변경: tools/db-backup/install.ps1(트리거 2개), ksa-db-backup.ps1(파일명·정리 패턴), README.md
- 사진 원본(Storage 영수증·사고·대차) PC 백업 추가 — DB 백업 직후 DB에 기록된 경로 중 아직 없는 파일만 `photos\`에 내려받음(누적·삭제 없음, 1회 최대 40분, 실패해도 DB 백업 유지)
  - 변경: tools/db-backup/ksa-db-backup.ps1(사진 백업 단계, $PhotoMinutes), install.ps1(첫 실행 10분)
- 사고접수 페이지 첫 접속 시 익명 로그인 완료 전 요청이 토큰 없이 나가 규칙에 거부될 수 있던 문제 수정(index.html과 동일 방식)
  - 변경: accident-report.html getAuthToken(), _anonSignInPromise
- 사진 백업 파일명을 차량번호로 시작하도록 변경 — `photos\{구분}\{차량번호}_{원래 파일명}`(사고사진 `{차량번호}_{사고ID}_{번호}`), 차량번호는 DB의 vehicles/{차량번호}·plate·사고 ourVehicle.plate에서 찾음, 기존 받은 파일은 재다운로드 없이 이름 변경, 대응표 `photos\index.csv` 생성
  - 변경: tools/db-backup/ksa-db-backup.ps1(Find-Photos(), Add-PhotoPath(), 사진 백업 단계), README.md
- index.html 상단 CHANGELOG 주석을 최근 5건으로 정리 — CHANGELOG.md에 없던 2026-10-27 ~ 2026-08-13 항목 33건을 이 파일로 옮김
  - 변경: index.html 주석, CHANGELOG.md

## 2026-11-12

- 백업·복원 점검: 운행기록 건수를 객체형 trips도 정확히 세도록 수정(복원 확인창 NaN 방지), 백업→복원 왕복 테스트로 fleet-data(차량·운행기록·사고·과태료·기타 하위 항목)와 연도 노드가 원본과 동일하게 복원됨을 확인
  - 변경: backupData(), restoreData()
- 자동 백업 보관 기간을 최근 7일치로 변경(7일 지난 파일 자동 삭제)
  - 변경: tools/db-backup/ksa-db-backup.ps1 ($KeepDays), README.md

- 관리자 PC 일일 자동 백업 추가 — Windows 작업 스케줄러로 매일 12:10(놓치면 PC 켜진 뒤) 대시보드 백업과 같은 형식(version 4)으로 문서\KSA-vehicle-backup에 저장, 새 백업 성공 시에만 이전 파일 삭제(최신 1개 유지)
  - 변경: tools/db-backup/ (ksa-db-backup.ps1, install-backup.bat, uninstall-backup.bat, README.md) — index.html 변경 없음

## 2026-11-11

- 관리자 링크에서 전용 로그인 화면 바로 표시, 로그아웃 후 전용 로그인으로 복귀
  - 변경: showAdminEntry(), exitToRole(), 관리자 진입 화면
- 전환용 기존 관리자 ID(admin → admin@ksa-log.com) 제거 — 주관리자 newhead 실로그인 확인 완료
  - 변경: ADMIN_ACCOUNTS
- 서브관리자 체계(주관리자 1 + 서브 최대 2) — 인증코드는 항상 주관리자 메일로 발송, 메일에 로그인 요청 ID 표시(재발송 포함)
  - 변경: sendAdminOtp(), tryAdminLogin()
- 관리자 로그인을 ID+비밀번호 방식으로 변경 — ID로 계정 이메일을 찾아 로그인(목록에 없는 ID는 비밀번호 오류와 같은 메시지), 계정 목록은 ADMIN_ACCOUNTS(최대 3명)
  - 변경: tryAdminLogin(), ADMIN_ACCOUNTS(기존 ADMIN_LOGIN_EMAIL 대체), 관리자 로그인 ID 입력칸
  - 배포 전 필요: Firebase Authentication 계정 생성, RTDB 보안 규칙 허용 목록에 계정 이메일 추가
  - 전환 기간에는 기존 계정을 ID `admin`으로 계속 사용 가능(새 계정 확인 후 제거 예정)
- 관리자 진입 화면 분리 — ?admin=1 접속 시 전용 관리자 로그인 화면 바로 표시, 로그아웃 후 전용 로그인 화면으로 복귀
  - 변경: showAdminEntry(), exitToRole(), 관리자 진입 화면(#roleOverlay.admin-entry)

## 2026-11-03

- 과태료 현황 단순화(업무 부담 최소화) — 납부 여부는 관리하지 않음
  - 처리상태(확인중·운전자 통보·납부완료) 선택, 미처리 필터, 처리 대기 "과태료 미처리" 제거
  - 등록 = 고지 내역 기록(위반일·차량·종류·금액·대상자·메모·등록일), 현황은 건수·금액 합계·대상자 수, 종류별·대상자별 집계만 표시
  - 엑셀 "과태료현황" 시트에서 처리상태 열 제거
  | 변경: renderFines(), registerFine(), pendingSummaryDetails(), openPendingRow(), exportToExcel(), updateFineStatus()·FINE_STATUSES 삭제
- 과태료·범칙금 등록·현황 관리 추가
  - 과태료 운전자 조회 결과에서 바로 등록: 운행자(조회된 운행자 버튼 선택 또는 직접 입력), 종류 버튼(속도위반·주정차위반·신호위반·버스전용차로·통행료 미납·기타), 금액, 메모(위반장소·고지서번호 등)
  - 같은 차량·일자·종류·금액이 이미 있으면 확인 후 등록, 운행자 미입력 시 "운행자 미확인"으로 등록 가능
  - 저장 위치 fleet-data/fines/{id} (사고 이력과 같은 건별 저장, 현행 RTDB 규칙 범위 내 — 규칙 변경 불필요, 기존 데이터 영향 없음)
  - 대시보드 "과태료·범칙금 현황" 섹션: 연도·미처리 필터, 차량번호·운행자 검색, 건수·금액 합계·미처리 요약, 종류별·운행자별(금액 상위) 집계, 처리상태(확인중·운전자 통보·납부완료) 변경, 삭제
  - 처리 대기에 "과태료 미처리"(납부완료 전) 추가, 엑셀 내보내기에 "과태료현황" 시트 추가(관리자만), 열람 전용 화면에서는 섹션 숨김
  | 변경: runFineLookup(), fineRegFormHtml(), pickFineChip(), registerFine(), renderFines(), updateFineStatus(), deleteFine(), pendingSummaryDetails(), openPendingRow(), exportToExcel(), applyViewerModeUI(), #fineSection

## 2026-11-02

- 기간 보고서 표가 PC 화면(1280px)에서 마지막 열(대여료)이 잘려 보이던 문제 수정 — 셀 여백 축소 | 변경: renderPeriodReport(), .pr-table
- 과태료·범칙금 운전자 조회 추가 ([데이터 관리▾ > 과태료 운전자 조회])
  - 고지서의 차량번호·위반일자로 당시 운행기록과 운행자 조회, 대차(렌터카) 차량번호면 대차 사용기간의 원차량 기록으로 조회
  - 같은 날 운행자가 여럿이면 모두 표시(운행기록에 시각 정보 없음), 기록이 없으면 직전·직후 기록 표시, 결과 복사
  | 변경: openFineLookupModal(), runFineLookup(), tripCovers(), fineTripLine()
- 처리 대기 항목 추가
  - 계약 만료 임박(4개월): 렌트 계약종료일 4개월 전부터 표시(입찰·신차 납품 기간 고려), 만료일이 지났는데 운용 중인 차량 포함
  - 운행자 중복(30일): 같은 운행자가 같은 기간(운행기간 겹침)에 다른 차량을 운행한 기록, 확인완료 처리 시 제외(dupDriverCheckedAt 필드 추가)
  | 변경: pendingSummaryDetails(), dupDriverTrips(), ackDupDriver(), renderPendingSummary()
- 기간 보고서 추가 ([데이터 관리▾ > 기간 보고서]): 월·분기·반기·연간 사업장별 요약, 인쇄/PDF 저장·엑셀 저장
  - 항목: 차량 수, 평균 가동율(월별표와 같은 기준), 업무 주행(수기 포함), 업무 운행 건수·주유비, 개인사용 건수·주유비, 출퇴근 건수, 사고 건수, 대여료(월 대여료 × 운용 개월)
  | 변경: buildPeriodReport(), openPeriodReportModal(), renderPeriodReport(), printPeriodReport(), exportPeriodReportExcel()
- 대시보드 상단 통계 기간 전환(누적·올해·이번 달·지난달, 운행 시작일 기준) | 변경: renderStats(), statPeriodRange()
- 화면 개선: 맨 위로 버튼이 입력칸·표를 가리던 문제 → 400px 이상 내려간 상태에서 위로 스크롤할 때만 2.5초 표시(입력 중 숨김), 종료거리 안내문구 "0" → "계기판 숫자"(흐린 색)
  | 변경: initScrollTopBtnVisibility(), .tr-end
- 관리자 운행자 이름 일괄 정리 기능 추가 ([데이터 관리▾ > 운행자 이름 정리])
  - 기록이 3배 이상 많은 이름과 한 글자 차이·한 글자 누락인 이름을 후보로 표시(기본 미선택, 해당 기록 차량·일자 예시 표시)
  - 관리자가 확인 후 체크, 바꿀 이름 수정, 목록에 없는 경우 직접 추가 → 변경 요약 확인 후 실행
  - 차량별로 서버 최신화 → user 필드만 변경 → 조건부 저장(충돌 시 재시도), submitter(제출 당시 입력값) 유지, 기록별 변경 이력에 남김
  - 열람 전용 모드에서는 메뉴 자동 숨김(화이트리스트)
  | 변경: openDriverRenameModal(), renderDriverRenameModal(), applyDriverRename(), addDriverRenameManual(), buildDriverRenameCandidates(), driverNameStats(), #driverRenameBtn
- QR 진입·첫 화면 지연 개선
  - 관리자 전용 라이브러리(엑셀·QR 생성·PDF) 화면 그리기를 막지 않도록 defer 로드
  - Paperlogy 폰트 WOFF2 추가(파일당 약 255KB→163KB), font-display:swap으로 폰트 로딩 중에도 글자 즉시 표시(TTF는 대체용·PDF용 유지)
  - 첫 화면 배경 이미지 축소(244KB→122KB), 이름 색인 다운로드는 첫 화면 표시 2초 뒤 시작
  | 변경: @font-face, fonts/*.woff2, images/home-bg.jpg, script defer, proceedEnterUserMode()
- 운행자 이름 확인창("혹시 아래 이름이 맞으신가요?")이 뜨지 않던 문제 수정
  - 원인: QR 진입은 해당 차량만 먼저 로드하고 전체 이름 색인은 백그라운드로 받는데, 그 전에 제출하면 QR 차량 기록만으로 비교됨
  - 제출 시 색인이 없으면 로드를 시작하고 완료까지 대기(최대 10초) 후 비교
  | 변경: confirmSimilarDriverNames(), refreshDriverNameIndex()
- 운행기록이 null 포함 배열(인덱스 0 등)이나 키가 듬성한 객체로 내려올 경우 차량 선택·관리자 화면 정렬에서 멈추던 잠재 오류 예방
  - 로드 시점(전체 로드·차량 단건 로드)에 null 제거 및 배열 변환으로 정규화, 백업 내보내기는 원본 그대로 유지
  - 호출하는 곳이 없던 이미지 전체화면 오버레이·함수, 사고보고서의 미사용 localDateKey() 삭제
  | 변경: tripsToArray(), fetchMergedFleetData(), #imgFullscreenOverlay, openImgFullscreen(), closeImgFullscreen(), accident-report.html localDateKey()
- 운행자 이름 오타(예: 양선식→양산식, 윤경규→경규, 홍진호→홍짐호)로 운행자별 집계가 갈라지는 문제 방지
  - 운행자 입력칸에 기존 운행자 이름 자동완성 추천(2회 이상 기록된 이름만, 기록 많은 순)
  - 제출 시 입력 이름이 명단에 없고 한 글자 차이·한 글자 누락(성 누락 포함)인 기존 이름이 있으면 선택창 표시: 후보 이름으로 변경 / 입력한 이름 그대로
  - QR 진입(해당 차량만 로드)은 전체 기록 기준 이름 색인을 백그라운드로 1회 받아 기기에 7일 캐시(서버 저장 없음, 화면 데이터·저장 대상 영향 없음)
  | 변경: refreshDriverNameIndex(), countDriverNames(), renderDriverNameDatalist(), findSimilarDriverNames(), nameEditDistanceLE1(), appChoice(), confirmSimilarDriverNames(), submitDirectInput(), proceedEnterUserMode(), addTripRow()(.tr-user list 속성)
- 대시보드 처리 대기 뱃지가 섹션 이동만 해서 어떤 차량 건인지 알 수 없던 문제 개선
  - 항목을 누르면 대상 건(차량번호·일자·사유) 목록이 펼쳐짐(다시 누르면 접힘), "해당 섹션으로 이동" 버튼 유지
  - 점검요청·주행거리 공백·늦은입력 겹침 건은 누르면 해당 차량 상세 창, 사고 미완료는 사고 이력을 차량번호로, 개인사용 증빙·주유비는 개인사용 목록을 운행자 이름으로 검색해 이동
  | 변경: pendingSummaryDetails()(pendingSummaryCounts 대체), renderPendingSummary(), togglePendingDetail(), openPendingRow(), CSS(.pending-detail, .pending-row)
- 관리자 로그인 시 30일 이내인데도 인증코드를 다시 요구하는 원인을 확인할 수 있도록 개선
  - OTP 화면에 사유 표시: 이 브라우저에 기기 기억 정보 없음 / 기간 만료(만료일시) / 서버 기록 없음 / 확인 오류
  - 기기 기억 확인이 일시 오류로 실패하면 1회 재시도, 기기 기억 저장 실패 시 로그인 직후 알림(기존엔 콘솔에만 기록)
  | 변경: isDeviceTrusted(), trustThisDevice(), tryAdminLogin(), verifyAdminOtp(), #otpTrustReason, CSS(.otp-trust-reason)

## 2026-11-01

- QA 후속 수정 (독립 검토·재현 테스트 결과)
  - 제출 저장 실패(동시 저장 충돌 재시도 소진·네트워크 오류) 시 이번 제출로 메모리에 추가된 기록을 되돌림 — "제출 확인" 재시도 때 영수증·주유게이지 사진 업로드가 건너뛰어져 증빙이 누락되던 문제, 다음 시작거리 검사 오판 수정
  - QR 빠른 로드에 사고 이력 포함 — 차량 알림 패널에 사고접수 이력이 빠지던 문제 수정
  - 내 제출 기록 수정: 동시 저장 충돌로 다시 저장할 때 새로 첨부한 영수증이 누락되던 문제 수정(파일 참조를 저장 성공 후 정리)
  - ETag 조회가 브라우저·망 환경에서 실패하면 일반 조회로 대체(저장 자체가 막히지 않도록)
  - 주행거리 공백: 인수/반납 구분 없는 과거 대차 기록은 비교에서 제외(오탐 방지)
  - 전체운행기록 업로드: 저장 실패 차량이 관리자 화면에서 사라지던 문제 수정
  - 운행기간 달력의 최대 선택일을 열 때마다 오늘로 갱신(자정을 넘겨 열어둔 화면)
  - 변경: `doSubmit()`, `loadVehicleForQr()`, `saveUserEdits()`, `fbGetWithEtag()`, `odoGapsForPlate()`, `applyTripRecordImport()`, `addTripRow()`

- 2차 점검 보완
  - 사용자 차량 선택(사업장·차량 드롭다운)을 DB 등록 차량 기준으로 변경 — 관리자 "차량 추가"·계약정보 업로드(차량 교체)로 등록한 차량도 운행기록 입력 가능(`userSelectableVehicles()`)
  - QR 차량이 미등록·운용중지면 사유(교체 차량 포함) 안내 후 잠그지 않고 직접 선택 가능
  - 사고보고서 접수 완료를 같은 기기 저장소(`ksaAccidentDone_{reqId}`)에도 기록 → 원래 입력 탭이 정리·새로고침돼도 화면 복귀·임시저장 복원 시 자동 완료 처리(제출 잠김 해소). 7일 지난 기록 자동 정리
  - QR 진입 시 해당 차량 노드만 로드(약 1.3MB → 차량 1대분), "내 제출 기록 수정" 조회 때 전체 로드(`loadVehicleForQr()`, `ensureFullDataLoaded()`)
  - QR 제출 후 같은 차량 자동 재선택(새 행·이전 종료거리 즉시 준비)
  - 계약정보 엑셀 반영·전체운행기록 엑셀 업로드·수기기록 업로드를 차량 단위 저장으로 전환(정보는 PATCH, 운행기록은 ETag 조건부 저장·충돌 시 재시도) — DB 전체 덮어쓰기 `saveData()` 제거
  - 시작거리가 이전 종료거리보다 작으면 제출 전 확인(오타·구간 겹침)
  - 변경: `buildBranchDropdown()`, `onBranchSelect()`, `proceedEnterUserMode()`, `loadUserEditable()`(async), `doSubmit()`, `doRestoreDraft()`, `submitDirectInput()`, `applyContractImport()`, `applyTripRecordImport()`, `handleManualMonthlyUpload()`, `openAccidentPopup()`, accident-report.html `submitAccidentReport()`

- 입력·관리 기능 보완 (시스템 검토 후속)
  - 제출 날짜 검증: 형식(YYYY-MM-DD)·실재 날짜(2/31 등 자동 이월 차단)·미래 날짜 차단 — 신규 제출·내 제출기록 수정·관리자 수정 공통(`tripDateError()`), 달력 선택 최대값 오늘
  - 동시 제출 유실 방지: 사진 업로드를 서버 재조회 전으로 이동 + 운행기록 경로 ETag 조건부 저장(if-match). 그 사이 다른 저장이 있으면(412) 다시 읽어 최대 3회 재시도, 관리자/내 기록 수정은 재저장 안내
  - 입력 오류 표시: 문제 칸 빨간 테두리 + 칸 아래 사유, 해당 칸으로 스크롤(다시 입력하면 해제)
  - 운행자 이름 기기 기억(localStorage, 대차 자동입력명 제외) — 첫 운행 행·내 제출기록 조회칸 자동 입력
  - 시작거리 공백 확인: 시작거리가 이전 종료거리보다 크면 제출 전 확인(대차·늦은입력 건 제외)
  - 변경 이력: 관리자/사용자 수정 시 바뀐 항목 `editLog`(기록별 최근 20건), 관리자 삭제 건 `deletedTrips` 보관 — 차량 상세 "변경 이력"
  - 주행거리 공백(누락 의심) 감지: 차량 카드 배지·차량 상세 목록, "확인완료"(`odoGapCheckedAt`)
  - 관리자 대시보드 상단 "처리 대기" 요약(점검요청·사고·개인사용 증빙·거리공백·늦은입력 겹침), 누르면 해당 섹션으로 이동
  - 신규 필드: `editLog`, `deletedTrips`, `odoGapCheckedAt` (기존 필드 변경 없음, DB 경로 추가 없음 → 규칙 변경 불필요)
  - 변경: `submitDirectInput()`, `doSubmit()`, `confirmAndSubmit()`, `refreshVehicleFromStorage()`, `saveVehicleToStorage()`, `saveVehicleMeta()`, `saveTripEdits()`, `saveUserEdits()`, `deleteTrip()`, `showUserFormErr()`, `addTripRow()`, `autoFormat*Date()`, `vcardHtml()`, `openVehicle()`, `renderAll()`

## 2026-10-29

- 모바일 관리자 화면 개선 (PC 화면 변경 없음)
  - 공유(및 데이터 관리) 드롭다운: 버튼이 화면 왼쪽에 있을 때 메뉴가 화면 밖으로 잘리던 문제 → 잘리면 왼쪽 끝 기준으로 펼침
  - 맨 위로 버튼(z-index 90→45)이 모달 위에 떠 있던 문제 수정
  - 공용차량 카드: 통계 4항목을 한 줄에 배치해 카드 높이 축소
  - 차량 상세 "건별 운행거리 추이" 차트: 모바일에서 축 글자가 과도하게 작아지던 문제(viewBox 폭 축소)
  - 변경: `toggleTbMenu()`, `openVehicle()`, `#scrollTopBtn`, CSS(`.tb-menu-list`, 최하단 `@media` `.vcard`)

- 차량 상세 모달 정리 + "오도미터" 용어 변경
  - 관리자 설정(지역구분 재배치·운용중지·차량개시일·재배치 이력)을 접이식 "차량 관리" 패널로 묶어 조회 정보가 먼저 보이게 함(기본 접힘, 모달을 다시 그려도 펼침 상태 유지 `vehAdminPanelOpen`)
  - 요약 수치(주행거리·주유비·건수·가동율·대여료·계약기간)를 타일형으로, 헤더에 지역구분·운용중지 배지 표시
  - 이모지 제거(수정 모드·이력 삭제·사고 이력·차량교체 이력·제출 원본 파일)
  - 모바일: 월별 가동율 12칸 한 줄 → 6칸×2줄, 운행기록 카드에서 값이 빈 항목 숨김(수정 모드 진입 시 `.is-editing`으로 전체 표시)
  - "오도미터 연결 확인" → "누적 주행거리 연결 확인", 수기기록 엑셀 양식 안내문도 동일하게 변경
  - 변경: `openVehicle()`, `toggleEditMode()`
- 관리자 대시보드 툴바 그룹화 + 섹션 카드화 (기능·배치 순서 동일)
  - 툴바: 새로고침·엑셀 내보내기만 노출, 계약정보/수기업로드/전체기록업로드/백업/복원은 "데이터 관리" 메뉴, 열람URL 2종은 "공유" 메뉴로. 테두리 색·이모지를 단일 스타일 + SVG 아이콘으로 통일
  - 섹션: 각 섹션을 흰 카드(`.dash-card`)로 감싸 구획, 펼친 상태에서만 제목 아래 구분선
  - 버그 수정: "공용차량 현황" 제목 클릭 시 차량 목록이 접히지 않던 문제(필터줄이 head와 body 사이에 있어 nextElementSibling이 어긋남) — 필터줄을 `#vehicleAreaWrap` 안으로 이동
  - 열람 전용 모드: `applyViewerModeUI()`가 메뉴 안쪽 버튼까지 화이트리스트 검사(새로고침·엑셀 내보내기만 노출 유지), 지역별 링크는 비교차트 카드 `#mccSection` 통째로 숨김
  - 신규: `toggleTbMenu()`, `closeTbMenus()` | 변경: `applyViewerModeUI()`, `adminRefresh()`(아이콘 유지 위해 라벨 span만 갱신)
- 관리자 대시보드 디자인 정리 + 모바일 가독성 개선 (PC 레이아웃 변경 없음)
  - 섹션 제목 중 "대차차량 사용이력 조회", "사고 이력"에만 붙어 있던 이모지 제거
  - 모바일(≤640px): 툴바 버튼 한 줄 가로 스크롤, 통계카드 주유비·대여료 2열 반폭, 운행자/개인사용/출퇴근/대차 표 셀 줄바꿈 방지(가로 스크롤)
  - 변경: 관리자 섹션 h2, 스타일시트 최하단 `@media (max-width:640px)`

## 2026-10-28 (3)

- 영수증 첨부 개선
  - 복수 영수증 병렬 업로드(장별 1회 재시도, 일부 실패 시 전체 미반영 유지) — 제출·내 제출기록 수정·관리자 첨부 공통
  - 관리자: 증빙 첨부된 개인사용 건에 추가(➕, 합계 최대 5장)·교체(🔄) 가능. 교체 시 이전 증빙은 `receiptHistory`(신규 필드)에 보관, Storage 원본 삭제 없음. 추가 건은 `receiptAdminAddedAt`(신규 필드)로 배지 표시
  - 신규: `uploadReceiptFilesParallel()`, `receiptPathsOf()`, `adminReceiptManageBtnsHtml()` | 변경: `doSubmit()`, `saveUserEdits()`, `adminAttachReceipt()`, `receiptStatusBadgeHtml()`

## 2026-10-28 (2)

- 시스템 점검 버그 수정
  - 운행자 이름·출퇴근구분·지역명 출력 시 `escapeHtml` 적용(저장형 XSS 방지)
  - 운용중지 차량 재등록 시 기존 계약·이력 정보 보존(병합), 차량번호 금지문자(`. # $ [ ] /`) 차단
  - 관리자 수정모드 상태 불일치(버튼 두 번 클릭) 수정 — `openVehicle()`에서 초기화
  - 엑셀 '차량현황' 가동율을 `ytdAvgUtilRate()`로 통일
  - 백업·엑셀·QR PDF 파일명 날짜 KST 기준(`todayLocalISO()`)
  - 사고접수 완료창 '닫기' 후 중복 접수 방지(accident-report.html)
  - 내 제출기록 저장 버튼 인자 제거, 중복 `fileToBase64()`·미사용 함수 3개 삭제

## 2026-10-28 (1)

- 저장 시 다른 사용자 운행기록 유실 위험 제거
  - 관리자 차량정보 변경(운용중지·재배치·재배치이력·차량개시일·차량추가)을 DB 전체 덮어쓰기 대신 해당 차량 메타 필드 부분저장(PATCH)으로 변경, 차량 완전삭제는 해당 차량 노드만 삭제
  - 운행기록 수정·삭제·점검완료/취소, 내 제출기록 수정, 사고이력 수정/삭제/완료처리를 차량·사고 1건 단위 읽기/쓰기로 변경
  - 최신 데이터 재조회 실패 시 전체 저장 차단(`_staleData`)
  - 2027년 이후 일자 수정/업로드 시 연도 노드 선로드, 미로드 연도 기록이 있으면 저장 중단
  - 2027~당해년도 연도 노드 전부 로드(2028년 연초 직전연도 미반영 방지), 연도 추가 로드 후 등록차량 기본값 보정
  - 변경: `saveData()`, `saveVehicleToStorage()`, `refreshDataFromStorage()`, `fetchMergedFleetData()`, `ensureYearLoaded()`, 관리자 차량정보/운행기록/사고 저장 함수 전반, `saveUserEdits()` | 신규: `fbPatch()`, `saveVehicleMeta()`, `deleteVehicleFromStorage()`, `refreshAccidentFromStorage()`, `saveAccidentToStorage()`, `refreshVehicleOrWarn()`, `unloadedTripYears()`, `ensureYearsLoadedFor()`, `applyRegistryDefaults()`

<!-- 아래 2026-10-27 ~ 2026-08-13 항목: index.html 상단 CHANGELOG 주석에서 옮김(2026-11-13) -->
## 2026-10-27

- 보안 점검 후속 조치 — ① DB 읽기를 인증(익명 포함) 사용자로 제한하는 규칙 전환에 대비해, 첫 접속 (또는 iOS 저장값 삭제 후) 시 익명 로그인 완료 전에 조회가 토큰 없이 나가던 문제 수정(getAuthToken이 익명 로그인 완료까지 대기, 실패 시 1회 재시도) ② 미사용 전용차량 페이지 배포 제거에 맞춰 관리자 상단 "전용차량 대시보드" 버튼 삭제 ③ 내 제출 기록 수정 목록의 data-plate/data-key 속성값 escapeHtml 처리(속성 주입형 XSS 방지)
  - 변경: getAuthToken(), 익명 로그인 초기화부, 관리자 상단 버튼영역, loadUserEditable() 목록 렌더
- '내 제출 기록 수정'에서 같은 휴대폰인데도 "제출 당시 기기가 아님"으로 막히는 문제 해소 — iOS Safari 7일 미사용 시 저장값 자동삭제, 카톡·카메라QR·홈화면 등 진입경로별 저장공간 분리로 기기토큰이 바뀌는 것이 원인. 요청에 따라 기기토큰 일치 조건을 제거하고 운행자명 + 제출일 기준 10일 이내만으로 조회·수정 허용(운행기록·사고이력 동일). editToken 필드는 기존대로 계속 저장(필드 변경 없음), 안내문구 수정
  - 변경: loadUserEditable(), 내 제출 기록 수정 안내문구
- 운행정보 제출 후 확인창이 늦게 뜨는 현상 개선 — 제출(doSubmit)마다 fleet-data 전체를 읽고 통째로 다시 쓰던 방식을 해당 차량 1대(fleet-data/vehicles/{차량번호} 및 연도노드의 해당 차량 trips)만 읽고 쓰도록 변경(저장 경로·필드 구조 동일, 필드 변경 없음). 부수 수정: ① 제출 전 서버 재조회 실패 시 낡은 데이터로 덮어쓰지 않도록 제출 중단, ② 저장 실패 후 "제출 확인" 재시도 시 영수증/게이지 사진이 조용히 누락되던 문제(첨부 참조를 저장 성공 후에 정리), ③ 2027년 이후 날짜 제출 시 연도노드 미로드로 저장 누락 방지
  - 신규: vehicleNodePath(), tripsToArray(), refreshVehicleFromStorage(), saveVehicleToStorage() | 변경: doSubmit()

## 2026-10-26

- 대시보드 "🚗 대차차량 사용이력 조회" 섹션 신규 — 대차 차량번호(부분입력) 검색 시 전 차량 trips의 대차인수~대차반납을 사용기간으로 묶어 인수일·반납일·원차량·지역구분·운행자·운행기록·상태 (반납완료/사용중/반납기록 없음/인수기록 없음) 표시, 조회 전용(데이터 변경 없음)
  - 신규: normDaeChaPlate(), daeChaUsagePeriods(), renderDaeChaHistory() | 변경: renderVehicles()
- 관리자 증빙 첨부도 복수 장(최대 5장) 선택 가능하도록 개선 — 파일 다중선택, 전 장 업로드 성공 시에만 반영, 2장 이상이면 receiptPaths 저장, 관리자 첨부 배지 원본버튼 장별 표시
  - 변경: adminAttachReceipt(), receiptStatusBadgeHtml()

## 2026-10-19

- 개인사용 주유영수증 복수 첨부(최대 5장, MAX_RECEIPT_FILES) 지원 — 촬영/앨범(다중선택)으로 추가 첨부·장별 삭제 가능, 전 장 금액 인식 시 합산 금액을 주유비에 자동 연동, 일자/유형은 1장이라도 부적격이면 부적격 처리. 업로드는 전 장 성공 시에만 반영(일부 실패 시 전체 첨부실패 처리). 복수 첨부 건은 신규 필드 receiptPaths 추가(receiptPath=첫 장, 기존 필드 변경 없음), 증빙상태 원본버튼 장별 표시
  - 신규: newReceiptEntry(), analyzeReceiptEntry(), aggregateReceiptEntries(), receiptEntriesHtml(), receiptAggSummaryHtml(), applyReceiptAggregate(), removeReceiptFile(), ueApplyReceiptAggregate(), ueRemoveReceiptFile(), receiptOriginalBtnsHtml() | 변경: onReceiptFileSelected(), ueReceiptFileSelected(), updateReceiptButtonStates(), resetReceiptState(), doSubmit() 영수증 업로드, saveUserEdits() 영수증 업로드, receiptStatusBadgeHtml(), 영수증 첨부 UI(제출/내 제출기록 수정)

## 2026-09-29

- 개인주유 증빙을 기한 내 올리지 못한 건에 대해 관리자가 대신 증빙 사진을 첨부할 수 있도록 개선. 개인사용 목록 증빙상태 열의 대기중/기한초과 건에 "📎 관리자 첨부" 버튼 추가(열람 전용 모드 제외), 사용자 화면과 동일한 압축(가로 1200px, JPEG 0.75) 후 receipts/에 저장하고 receiptAttachedBy:'admin' 신규 필드로 표시(기존 필드 변경 없음, OCR 판정 생략)
  - 신규: adminReceiptAttachBtnHtml(), adminAttachReceipt() | 변경: receiptStatusBadgeHtml()

## 2026-09-08

- 엑셀 업로드(수기기록, 1~7월) 반영 데이터가 관리자 화면 직후엔 보이지만 열람 전용 링크(?view=readonly, Firebase 재조회 시)에서는 월별 가동율 표·연도 드롭다운이 통째로 비어 보이던 버그 수정. 원인: v.manualMonthly[year]의 키(1~7월)가 연속된 작은 정수라 Firebase가 배열로 자동 변환해 저장하며, 미사용 인덱스(0번)에 null이 채워져 반환됨 → vehicleStatsOf()의 manualDist 계산에서 Object.values() 순회 중 null.distance 접근으로 TypeError 발생 → renderVehicles() 중단으로 이후 renderMonthly()까지 미실행
  - 변경: vehicleStatsOf() manualDist 계산부(null 항목 방어)

## 2026-08-31

- (2) 이전 행선지 미표시 버그 수정 — getLastTripMeta()가 존재하지 않는 last.destination 필드를 참조해 항상 빈 값 반환하던 오류. 실제 저장 필드명인 dest로 수정
  - 변경: getLastTripMeta()
- (1) 공용차량 운행정보입력: 차량 선택 시 이전 운행기록의 종료거리·운행자 카드 아래에 "이전 행선지"를 두 번째 줄로 추가 표시. 40자 초과 시 말줌표로 자동 처리
  - 신규: destination 필드 반환 | 변경: getLastTripMeta(), onVehicleSelect(), onVehicleSelectAsync()

## 2026-08-26

- 지역본부별 열람URL 모달에 "전체 지역본부 통합" 링크 1건 추가 — 10개 지역본부 (강원지부·충남지부 포함)를 하나의 링크로 합쳐서 열람. DT센터/퓨처캠/국가기술표준원(파견)은 기존 개별 지역 링크와 동일하게 제외됨
  - 신규: REGION_ALL_TOKEN | 변경: openRegionUrlModal()

## 2026-08-19

- 개인사용(주말·공휴일 사용) 체크 시, 실제 운행기간이 주말·공휴일에 해당하지 않는 경우(운행기간 입력란 하단 경고 문구만으로는 화면에 안 보여 문제없는 것으로 오인할 수 있음) 운행기간 입력란으로 자동 스크롤 이동하여 즉시 보여주도록 개선
  - 변경: togglePersonalUse()

## 2026-08-18

- 롱프레스 시 텍스트 선택/콜아웃 메뉴 방지 적용(dedicated-driver-input.html에 이미 있던 패턴을 이식) — body에 user-select:none/-webkit-touch-callout:none, input/ textarea/select는 user-select:text로 예외 처리
  - 변경: <style> body/input 규칙 추가
- 대차인수/반납 체크 표시된 행이 원 차량 가동율 계산에 포함되던 문제 수정. 대차 기간에는 원 차량이 정비 등으로 운행 불가 상태였으므로 해당 행(인수/반납 체크 건)을 가동율 산정 대상에서 제외(개인사용·출퇴근사용과 동일 방식). 단, 대차기간 중 별도로 제출된(인수/반납 체크가 없는) 운행기록은 정상 운행으로 간주해 계속 포함
  - 변경: calcUtilization(), monthlyUtilForPlate(), ytdAvgUtilRate(), renderRegionSummary() tripsByBranch 집계
- 대차 인수/대차반납 체크 시 개인사용·주유비입력 체크박스와 출퇴근사용 버튼을 비활성화(이미 체크·선택되어 있었다면 자동 해제)하고, 운행자명을 "롯데렌탈"로 자동 표시(원래 입력값은 보관). 대차 체크를 모두 해제하면 비활성화 해제 및 운행자명 원복
  - 신규: applyDaeChaAuxRestrictions() | 변경: toggleDaeChaPickup(), toggleDaeChaReturn()
- 지역본부 카드 헤더의 "N대 · 평균 가동율 X%"가 그 아래 개별 차량 카드들의 평균가동율과 맞지 않고 비정상적으로 높게 표시되던 버그 수정(예: 카드별 0/82/18/45%인데 헤더는 89%). 원인: 헤더 평균은 vehicleStatsOf().util.rate(=구형 calcUtilization, 최초~최종 운행일 사이 업무일수 기준)를 쓰고 있었는데, 이 방식은 짧은 기간에 운행이 몰린 차량을 실제보다 훨씬 높게(최악 100%) 계산하는 문제로 이미 폐기되어 카드 자체는 ytdAvgUtilRate()로 교체된 상태였음(같은 날짜 커밋) — 헤더만 구형 계산식이 그대로 남아있었던 것. 헤더 평균도 카드와 동일하게 ytdAvgUtilRate()를 사용하도록 통일
  - 변경: renderVehicles() 내 region-group 평균 계산부
- 관리자 수정모드/사용자 자가수정(10일 이내) 저장 시 "종료거리가 시작거리보다 작거나 같습니다" 오류로 저장이 전면 차단되던 버그 수정. 원인: 저장 전 검증 루프가 수정 대상 행뿐 아니라 표시된 모든 행을 검사하는데, "대차인수만 하고(반납 아님) 그날 운행하지 않아 종료거리=시작거리 (0km)로 자동 처리된" 정상 기록(제출 단계에서는 이미 허용되는 케이스)이 같은 표에 있으면 그 행 때문에 다른 행 편집·저장까지 함께 막혔음. 사용자 제출 단계(submitDirectInput)와 동일한 예외를 두 저장 함수에도 적용
  - 변경: saveTripEdits(), saveUserEdits()
- 차량카드·차량상세 모달 상단 "가동율"을 "평균가동율"로 명칭 변경하고 계산 방식 교체. 기존 calcUtilization()(최초~최종 운행일 사이 업무일 기준)은 운행기록이 짧은 기간에 몰려있으면 실제보다 훨씬 높게(최악 100%) 표시되는 문제가 있었음(예: 8월 들어 1건만 입력된 차량이 100%로 표시). 월별 실제 업무일수 대비 비율을 월 단위로 평균하는 방식(ytdAvgUtilRate 신규)으로 교체하되, SYSTEM_LIVE_YM(2026-08, 실사용 개시월) 이후 달은 무운행이어도 "데이터없음"으로 제외하지 않고 0%로 반영해 저조/미운행 신호가 가려지지 않게 하고, 진행 중인 이번 달은 그 달 전체 업무일이 아닌 "오늘까지 경과한 업무일"을 분모로 사용
  - 신규: ytdAvgUtilRate(), SYSTEM_LIVE_YM | 변경: vcardHtml(), openVehicle() 모달 상단 통계부
- Google Cloud Vision OCR 월간 무료 한도(1,000건) 소프트 캡 추가 — 개인 명의로 결제계정이 걸려있어 "혹시라도 1원이라도" 과금되는 상황을 막기 위함. Vision API 호출 직전에 이번 달 누적 호출 건수를 Firebase(system-meta/ocrUsage/{yyyy-mm})에서 확인 후 1건씩 증가시켜 저장하고, 900건 도달 시 관리자에게 EmailJS로 1회 경고 이메일 발송, 1,000건 도달 시 그 이후 호출은 API 자체를 건너뛰어 무료 한도 초과(과금)를 원천 차단. 한도 도달 후에도 영수증 첨부(업로드)는 정상 동작하며 금액/일자 자동인식만 비활성화되어 기존 "OCR 인식 실패" 흐름(담당자 수기 확인)으로 자연스럽게 전환됨. Google Cloud Console의 API 할당량 하드캡을 최종 방어선으로 병행 설정 권장
  - 신규: ocrMonthKey(), checkAndIncrementOcrUsage(), notifyOcrUsageWarning() | 변경: callVisionOcr()
- "영수증 첨부해서 제출했는데 대기중으로 표시된다"는 재현 테스트 보고에 따라 doSubmit() 영수증 업로드 로직 보강. ① 일시적 통신 오류 대응을 위해 1회 재시도 추가. ② "나중에 첨부"가 아닌데도 실제 File 참조가 비어있는 경우(모바일 카메라 앱 전환 중 페이지 새로고침 등)도 동일하게 실패로 기록해 경고 팝업이 뜨도록 함
  - 변경: doSubmit()
- 통신 상태가 나쁠 때 "사업장을 선택해도 차량번호 목록이 안 나타남"(체감상 사업장 목록 자체가 한참 이따가 뜸) 버그 수정. 원인: 사업장 드롭다운(buildVehicleDropdown())이 loadData()(Firebase 로드, 최대 15초 타임아웃) 완료 후에야 채워지도록 되어 있었는데, 사업장 목록은 정적 배열 FLEET_REGISTRY만으로 구성 가능해 네트워크를 기다릴 필요가 없었음. proceedEnterUserMode()에서 loadData() 호출 전에 buildVehicleDropdown()을 먼저 동기 호출해 즉시 렌더링. loadData() 완료 후 재구성은 사용자가 이미 사업장을 선택한 경우(입력중인 내용 보호) 건너뛰도록 제한
  - 변경: proceedEnterUserMode()
- 개인주유 영수증을 가로로 촬영/첨부한 경우 OCR 줄 인식 순서가 흐트러져 금액을 오인식할 위험이 있다는 지적에 따라, 업로드 시 자동 회전(가로→세로) 전처리 추가. <img> 디코딩 결과 기준 width가 height보다 10% 이상 크면(가로 판정) 캔버스로 시계방향 90도 회전해 세로로 정규화 후 OCR·썸네일·실제 업로드(Storage) 모두에 동일한 파일을 사용. 회전 처리 중 오류가 나도 예외 없이 원본 파일로 폴백해 OCR/첨부 자체를 막지 않음
  - 신규: normalizeReceiptOrientation() | 변경: onReceiptFileSelected(), ueReceiptFileSelected()
- 개인주유 영수증 OCR 금액 오인식 버그 수정. 화질이 선명한 영수증(신반포주유소 사례) 에서도 42,000원을 405원 등으로 잘못 인식하는 문제 발생 — 원인은 parseReceiptAmount()가 "합계금액/승인금액" 등 키워드 줄 바로 다음 줄의 숫자를 무조건 후보로 포함시켰는데, 다음 줄이 우연히 거래번호/승인번호/가맹점번호 같은 콤마 없는 ID성 숫자 줄이면 그 값이 금액으로 오인식됨(예: "거래번호 :S6-4052" → 정규식이 앞 3자리 "405"만 그리디하게 매칭). 키워드 줄 자체에 숫자가 있으면 그것만 사용, 없을 때만 다음 줄을 보되 ID류 줄은 제외하고 콤마 형식(천단위 구분자) 숫자만 인정하도록 수정. 소수점 수량("22.117"L)의 소수점 뒷자리 오매칭도 음의 후방탐색으로 함께 차단
  - 변경: parseReceiptAmount()
- 연도별 데이터 분리 구현(2027년부터 적용, 2026년까지 데이터는 그대로 유지·마이그레이션 없음). 2026년까지는 기존 fleet-data 노드에 계속 저장, 2027-01-01부터의 신규 운행기록은 fleet-data-{연도} 별도 노드에 저장 — 매 로드/저장 시 오가는 데이터가 연도 단위로 리셋되도록. 메모리상 trips는 기존처럼 연도구분 없는 통합 배열 유지(하위 함수 무변경), saveData()만 저장 시점에 연도별로 분리해서 씀. Node.js 시뮬레이션으로 5개 시나리오 검증 완료. ⚠ 2027년 전 Firebase RTDB 규칙이 fleet-data-{연도} 경로도 허용하는지 확인 필요
  - 신규: tripYear(), yearNodeKey(), fetchMergedFleetData(), ensureYearLoaded() | 변경: loadData(), saveData(), refreshDataFromStorage(), availableYears(), renderMonthly(), backupData(), restoreData()

## 2026-08-17

- 운영 DB 네트워크 부담 검토 후속 조치. ① 관리자 대시보드 자동 새로고침(30초 폴링) 제거, "⟳ 새로고침" 버튼(수동)으로만 갱신하도록 변경 — 데이터가 쌓일수록 폴링마다 전체 fleet-data를 반복 다운로드하던 부담 제거. ② 사고접수 사진(accident-report.html) 저장 방식을 기존 base64(fleet-data 직접 내장)에서 영수증과 동일한 Firebase Storage 업로드 방식으로 전환, fleet-data에는 Storage 경로(path)만 저장 — 신규 접수건부터 적용되며 기존 base64(url) 데이터도 그대로 호환 표시. 화면에 실제 노출되는 썸네일만 지연 로딩(hydrateAccidentThumbnails)
  - 신규: fetchAccidentPhotoUrl(), hydrateAccidentThumbnails(), viewAccidentPhotoByPath(), uploadAccidentPhotoToStorage()(accident-report.html) | 변경: accidentCardHtml(), loadUserEditable(), loadData()/enterAdminMode()/enterViewerMode()/exitToRole()(폴링 제거)
- 개인사용/차량 모니터링 표현·기준 4건 조정. ① "문제건" 표현을 "확인필요"로 순화(섹션 제목 배지, 전체보기/확인필요 건만 보기 토글 버튼, 목록 상단 안내문구, 빈 목록 안내문구 — 4개소). ② 과소주유 허용오차 FUEL_UNDERPAID_TOLERANCE_WON을 3,000원→1,000원으로 축소(요약카드 문구는 상수값 참조라 별도 표기 변경 없이 자동 반영). ③ "주유적정성" 열 배지에 예상 최소 유류비 대비 실제 주유비 차액을 천원단위(반올림)로 병기(예: "⚠️ 과소 (-2천원)", "✅ 적정 (+1천원)"). ④ 미운행 VEHICLE_IDLE_ALERT_DAYS(10일) 이상 경과 차량의 차량카드 테두리를 붉은색(var(--bad))으로 강조 표시
  - 변경: renderPersonalUseList(), vcardHtml()
- 개인사용/차량 모니터링 3건 보완. ① 과소주유 판정 기준을 완화 — 예상 최소 유류비보다 FUEL_UNDERPAID_TOLERANCE_WON(3,000원) 이내로 적은 경우는 오차범위로 보고 "적정"으로 인정 (기존엔 1원이라도 부족하면 과소로 판정해 너무 타이트했음). ② 개인사용 문제건 모니터링(요약카드· 기본목록)을 PERSONAL_MONITORING_SINCE(기능 도입 시점, 2026-08-17 20:31 KST) 이후 제출건만 대상으로 제한 — 도입 이전 과거 기록까지 소급 판정하지 않도록 함(검색·전체보기로는 과거 기록도 계속 조회 가능). ③ 차량별 "미운행 N일째" 모니터링 신규 추가 — VEHICLE_IDLE_ALERT_DAYS(10일) 이상 운행기록이 확인되지 않는 차량을 차량카드 배지 및 "공용차량 현황" 제목 배지(⚠ 미운행 N대)로 표시(운행기록이 아예 없는 차량도 동일하게 포함)
  - 신규: isMonitoredTrip() | 변경: isFuelUnderpaid()(허용오차 반영), renderPersonalUseList()(모니터링 대상 필터링), vehicleStatsOf()(idleDays 신규 반환), vcardHtml()(미운행 배지), renderVehicles()(제목 배지 집계)
- 관리자 대시보드에 개인사용 증빙/주유 모니터링 기능 신규 추가. 기존에는 "주말 및 공휴일 개인사용 현황" 섹션이 운행자 이름을 검색해야만 내용이 표시되어(검색 전엔 "엑셀에서 확인" 안내만 노출), 부적격 증빙이나 과소주유 건을 관리자가 이름을 모르면 찾을 방법이 없던 문제 해결. ① 섹션 제목에 전체 문제건수 배지 추가(펼치지 않아도 확인 가능), ② 요약카드 2종 (🧾 증빙 부적격·기한초과 N건 / ⛽ 과소주유 N건) 상시 표시, ③ 검색어가 없으면 기본적으로 "문제건만" 표시하도록 변경(이름을 몰라도 즉시 확인), "전체보기" 버튼으로 전체 이력도 확인 가능, ④ 테이블에 "주유적정성" 열 신규 추가(estimateMinFuelCost 기준 과소/적정 배지, 과소 시 예상 최소 유류비 툴팁)
  - 신규: isReceiptProblem(), isFuelUnderpaid(), togglePersonalShowAll() | 변경: renderPersonalUseList()
- 제출 확인 팝업(submitConfirmOverlay)의 "개인사용" 배지 옆에, 영수증을 "나중에 첨부"로 선택한 건은 "⏳ 증빙 나중에 첨부" 배지를 함께 표시해 최종 제출 전에 인지할 수 있도록 개선
  - 변경: showSubmitConfirm()
- 주말·공휴일 개인사용 체크 후 영수증 첨부 3버튼(촬영/앨범/나중에 첨부) 중 아무것도 선택하지 않아도 운행기록 제출이 그대로 완료되던 버그 수정. 개인사용 건은 반드시 셋 중 하나를 선택해야 제출 가능하도록 제출 전 검증에 차단 로직 추가. 임시저장 복원 시 "나중에 첨부"를 선택했던 상태도 함께 복원되도록 doRestoreDraft() 보정(파일 자체는 기존과 동일하게 복원 불가 — 재첨부 또는 "나중에 첨부" 재선택 필요)
  - 변경: submitDirectInput(), doRestoreDraft()
- "내 제출 기록 수정" 화면 2건 수정. ① 개인사용(주말·공휴일) 기록에서 최초 제출 시 "나중에 첨부"를 선택해 영수증을 첨부하지 못한 건을 이 화면에서 실제로 첨부할 수 있는 버튼이 없던 문제 → 개인사용 체크된 기록 카드에 촬영/앨범 첨부 버튼과 OCR 인식(금액·일자·영수증 종류 판정)을 추가하고, 저장 버튼을 눌러야 실제 업로드·반영되도록 구현(제출 당시와 동일한 OCR 로직 재사용). ② 차량별로 기록을 묶어 표시할 때 그룹 내부만 오름차순으로 재정렬되어 방금 입력한 기록이 카드 맨 아래에 표시되던 버그 → 상단 "최신순 정렬"과 동일하게 내림차순으로 통일
  - 신규: ueReceiptAttach(), ueReceiptFileSelected() | 변경: loadUserEditable()(영수증 첨부 영역 렌더링, 차량별 그룹 정렬), toggleUePersonal(), saveUserEdits()(영수증 업로드 반영)

## 2026-08-16

- 수행기사(회장차) 근로시간 입력 근로기준법 준수 검증 추가. ① 심야시간(22:00~06:00, 제56조) 구간은 실제 근로시간 범위 밖이거나 22:00~06:00 밖이면 제출 차단, 근로종료가 22:00 이전이면 "심야시간 구간 추가" 버튼 자체를 비활성화. ② 휴게시간(제54조: 근로 4시간→30분/ 8시간→1시간) 법정 최소치 미달 시 제출 차단, 부족분을 실시간 안내문구로 표시
  - 변경: dedicated-driver-input.html(신규: getWorkSpanMins()/isNightEligible()/ normalizePeriodToWorkDay()/requiredRestMinutes()/validateOvertimePeriods()/ updateNightEligibilityUI()/updateRestMinReqNote()/addOvertimePeriodUI(), 수정: calcWorkTotal()/submitLog())

## 2026-08-13

- 모바일 UI/데이터 버그 3건 수정. ① 차량상세 모달 "재배치 일자" input[type=date]가 좁은 화면에서 다른 입력칸과 동일한 flex-basis(120px)로 줄어들며 "YYYY. MM. DD." 표기가 잘려 보이던 문제 → 날짜 입력만 최소폭(158px) 확보하는 미디어쿼리 추가. ② 점검요망 건을 "완료처리"(maintenanceResolved=true)해도 차량카드 "점검필요 N건" 배지가 계속 남아있던 문제 → vehicleStatsOf() issues 집계에서 완료처리된 건 제외. ③ 늦은입력 겹침(⚠ 확인필요) 배지가 "어떤 기록과 겹치는지" 정보 없이 일반 안내문구만 떠서 관리자가 원인 파악이 어렵던 문제 → 겹친 상대 기록의 일자/운행자/시작~종료거리를 lateEntryConflictWith로 함께 저장해 배지 툴팁에 노출 (기존에 이미 저장된 과거 기록은 상대 기록 정보 없이 기존 안내문구만 표시됨)
  - 변경: vehicleStatsOf(), doSubmit() newTrip 생성부, 차량상세 트립 테이블 확인필요 배지 title 전부 앱 내부 커스텀 모달로 교체(총 32곳: index.html 18, dedicated-admin-dashboard.html 13, dedicated-driver-input.html 4, accident-report.html 2). 네이티브 다이얼로그는 "example.com 내용:" 등 사이트 출처 문구가 브라우저 보안 정책상 자동으로 붙어 JS로 제거 불가능했던 문제(예: "점검·정비 완료" 확인창)를 해결. index.html/accident-report.html은 기존 CSS 변수(--navy 등) 톤, dedicated-*.html 2종은 전용차량 디자인가이드(다크/베이지, --ded- 변수) 톤으로 각각 스타일링. Promise 기반으로 구현되어 결과를 기다려야 하는 호출부는 async 함수로 전환(모두 onclick에서만 호출되는 함수라 안전) | 신규: appConfirm(), appAlert(), appPrompt()(index.html), appConfirm()/appAlert()(dedicated-admin-dashboard.html, accident-report.html), appConfirm()(dedicated-driver-input.html) | 변경: deleteVehicleForever(), deleteTrip(), resolveMaintenance(), unresolveMaintenance(), resolveAccidentAsUser(), unresolveAccidentAsUser(), deleteBranchHistoryEntry(), deleteAccidentRecord(), applyTripRecordImport(), applyContractImport(), removeTripRow(), cancelAccidentReport(), submitDirectInput() 등 다수 함수의 confirm/alert 호출부

## 2026-08-07 (7)

- 전용차량 기사님 입력화면(회장차 수행기사 모드 중심) 일괄 수정요청 반영. KSA직원 모드·전무이사 차량 화면 레이아웃은 요청에 따라 변경하지 않음(QR 안내문구만 추가).
  ① 회장차 수행기사 모드: 근로/대기/휴게시간 산정을 위해 "운행기간"(범위) 대신 "운행일자" 단일 입력으로 전환(`singleDateRow` 신규, `dateRangeRow`와 토글). KSA직원 모드·전무이사 차량·기존 기록 수정 화면은 기존 "운행기간" 범위 입력 그대로 유지.
  ② 회장차 수행기사 모드에 "출발 등록"/"도착 등록" 2단계 제출 방식 복원 — 출발 등록 시 `status:'open'` 상태로 출발지·시작시각·시작거리만 저장하고, 같은 날짜에 열려있는 기록이 있으면 자동으로 "도착 등록" 단계로 전환되어 도착지·종료시각·종료거리를 이어서 입력받아 `status:'complete'`로 완료 처리. 도착 등록 단계에서는 출발 시 입력한 정보를 읽기 전용 요약으로 상단에 표시. 상태 판단·전환 로직 신규(`driverPhase`/`openTripIndex` 상태변수, `refreshDriverPhase()`/`renderDriverPhaseUI()`/`isChauffeurMode()`), 제출 버튼 라벨이 단계에 따라 "출발 등록"/"도착 등록"으로 자동 전환.
  ③ QR 스캔 안내 배너 추가: 회장차 수행기사 모드는 출발 등록 단계(운행 시작 전)와 도착 등록 단계(운행 종료 후) 각각 별도 안내 문구 노출(`qrBannerStart`/`qrBannerEnd`), 전무이사 차량은 운행 종료(제출) 시점에만 안내 문구 노출(`qrBannerJeonmu`) — 전무이사 차량은 시작/종료 단계 구분 없이 기존과 동일하게 한 번에 제출.
  ④ 점검요청 패널 하단에 롯데렌터카 대표번호(1588-1230) 전화연결 링크 및 자체 접수 안내문구 추가.
  ⑤ "내 운행기록 확인/수정" 목록의 날짜 표시를 `formatYYMMDD()`로 통일(YYYY-MM-DD → YY-MM-DD), 수정 배너 문구도 동일하게 적용.
  ⑥ 주유금액 입력 시 천 단위 콤마 자동 표시(`formatFuelCostInput()` 신규, `type="number"`→`type="text"`+`inputmode="numeric"`로 변경), 저장/수정 시 콤마 제거 후 숫자로 파싱.
  ⑦ 달력 아이콘 미노출 재발 수정 — `-webkit-appearance:none`이 부모 `input[type=date]`에 걸려 있으면 일부 Android Chrome/WebView에서 `::-webkit-calendar-picker-indicator` 자체가 렌더링되지 않는 것이 원인. 인디케이터에 `-webkit-appearance:auto`를 명시적으로 재지정.
  ⑧ 운행기간/운행일자 입력창에서 날짜 선택 시 오버레이 텍스트(YY-MM-DD)가 줄바뀜하던 문제 수정 — `.date-fmt`에 `white-space:nowrap` 추가, 날짜 필드 최소 폭·아이콘 여백 조정.
  ⑨ 수행기사 페이지(회장차 수행기사 모드) 출발지/도착지 입력창의 "예: 본사" placeholder 예시 제거, 행선지 입력 위치를 도착지 입력 위(출발지→행선지→도착지 순)로 재배치.
  | 변경: dedicated-driver-input.html(CSS `.ded-date-range`/`.ded-maint-hotline`/`.ded-qr-banner`/`.ded-phase-toggle`/`.ded-readonly-summary` 신규·수정, HTML TRIP 섹션 구조 재편(`dateRangeRow`/`singleDateRow`/`routeNoteRow`/`startOdoRow`/`endOdoRow`/`distanceRow`/`driverPhaseToggle`/`qrBannerStart`/`qrBannerEnd`/`qrBannerJeonmu`/`startPhaseSummary` id 신규), JS `refreshHoegjangLayout()`/`submitLog()`/`resetFormAfterSubmit()`(연동)/`initDates()`/`startEditRecord()`/`loadMyRecords()` 수정, `syncSingleDateDisplay()`/`refreshDriverPhase()`/`renderDriverPhaseUI()`/`isChauffeurMode()`/`formatFuelCostInput()` 신규)

## 2026-08-07 (6)

- 전용차량 수정요청사항 후속 반영(6항에서 보류했던 항목 포함).
  ① 관리자 대시보드 운행기록 표: 전무이사 차량으로 필터링 시 컬럼 헤더·셀 라벨을 "구간"→"행선지"로 전환하고 화살표(→) 없이 행선지만 표시(회장차·전체보기는 기존 "구간 A → B" 유지). `VEHICLES`에 `chairman` 필드 추가.
  ② 기사님 입력화면 헤더 레이아웃 재구성: 상단 줄(슬로건+로고 / EXECUTIVE VEHICLE LOG)과 하단 줄(모델명 / "회장"·차량번호 칩)의 2행 구조로 변경.
  ③ 운행기간 달력 아이콘 미노출 버그 수정 — `color-scheme:dark`로 브라우저가 이미 밝은 기본 아이콘을 그리는데 여기에 `filter:invert()`를 걸어 다시 어두워지던 것이 원인. CSS mask로 아이콘 모양만 가져와 베이지(`--ded-beige`)로 직접 채색하도록 변경.
  ④ 대리운전 사유 placeholder를 원래 문구("예시: 고객사명, 행사명 / 미팅, 네트워킹 등")로 복원, 라벨 폭 축소 및 해당 입력창 placeholder만 폰트 축소(13px)해 좁은 화면에서 우측이 잘리지 않도록 조정.
  ⑤ 177호1673(회장차) 차량번호 칩 위 라벨을 "한국표준협회"→"회장"으로 변경(전무이사 차량은 기존 조직명 그대로 유지).
  | 변경: dedicated-admin-dashboard.html(`VEHICLES` chairman 필드, `renderTrips()` 구간/행선지 분기), dedicated-driver-input.html(CSS 헤더 `.ded-header-top`/`.ded-header-bottom`/`.ded-header-right`, 달력 피커 mask, 대리운전 사유 placeholder, HTML 헤더 구조, JS `switchVehicle()`)


- 전용차량 관리자 대시보드/기사님 입력화면 수정요청사항 일괄 반영.
  ① 관리자 대시보드 로그인 화면: 제네시스 로고 위에 KSA 슬로건 마크 추가.
  ② 로그인 화면 샘플 계정 안내 박스·문구 삭제, 계정을 담당자 실계정으로 연동(입력창 기본값·세션 표시·열람이력 예시 데이터 모두 갱신).
  ③ "EXECUTIVE FLEET" → "EXECUTIVE VEHICLE LOG"로 수정(그 외 "FLEET" 표기 잔존 없음을 확인).
  ④ 운행기록 목록 날짜 표시 오류 수정 — `(t.dateFrom||'').slice(0,5)`가 "YYYY-MM-DD" 앞 5자만 잘라 "2026-"로 표시되던 버그를 전체 날짜 표시로 수정.
  ⑤ 전무이사 차량 운행기록의 "구간" 표기를 유지(회장차와 표 컬럼을 공유하는 구조상 이번 변경 범위에서는 보류 — 후속 작업 필요, 9항 미결 이슈에 추가 예정).
  ⑥ 기사님 입력화면(수행기사 모드): 과거 도입되었던 "QR 1개로 출발/도착 이중 등록" 방식(`checkQrPhase`/`enterDepartPhase`/`enterArrivePhase`, 출발·도착 단계 분리 입력)을 요청에 따라 완전히 제거. 출발지·도착지·시작시각·종료시각을 다른 모드와 동일하게 한 화면에서 함께 입력받아 한 번에 제출하는 기존 방식으로 복원. KSA직원 모드·전무이사 차량 화면은 원래부터 단일 화면 입력 방식이었으므로 변경 없음.
  | 변경: dedicated-admin-dashboard.html(로그인 게이트 마크업/CSS `.gate-mark`/`.gate-sample*` 삭제, `KSA_SLOGAN_MARK` 상수 신규, `loadTripsFromFirebase()` 날짜 매핑 수정), dedicated-driver-input.html(`checkQrPhase()`/`enterDepartPhase()`/`enterArrivePhase()` 삭제, `refreshHoegjangLayout()`/`submitLog()`/`prefillStartOdoFromHistory()`/`startEditRecord()` 단순화, `qrPhase`/`pendingDepartData`/`qrPhaseCheckSeq` 상태변수 및 관련 배너 마크업·CSS 삭제)

## 2026-08-07 (4)

- 전용차량 기사님 입력화면 UI 재정비 및 계약정보 오류 수정 일괄 반영.
  ① 헤더 레이아웃 재구성: 슬로건+로고(좌) / EXECUTIVE·VEHICLE LOG 2줄 라벨(중) / 사업장명·차량번호칩(우) 3열 그리드로 변경, 모델명은 그리드 하단 전체너비 줄로 이동.
  ② 운행기간 날짜: 오버레이 표시 폰트 14px→17px(다른 입력항목과 동일)로 확대, `::-webkit-calendar-picker-indicator`에 `filter:invert(1)` 적용해 다크 배경에서 보이지 않던 달력 아이콘 노출.
  ③ 운행정보 필드 순서 개편: 출발지→시작시각→도착지→종료시각→시작거리(우측정렬)→종료거리(우측정렬)→주행거리(자동)→행선지 순으로 재배치, "시작 계기판"/"종료 계기판" 라벨 및 안내문구를 "시작거리"/"종료거리"로 통일.
  ④ 이전 종료거리 자동연동: `prefillStartOdoFromHistory()` 신규 — Firebase에 저장된 해당 차량의 가장 최근 운행기록 종료거리를 다음 입력 시작거리에 자동 채움(차량/모드 전환, 회장차 새 출발 등록 시점에 호출). 제출 직후에는 네트워크 재조회 없이 방금 제출한 `trip.endOdo`를 바로 다음 시작거리로 반영(`resetFormAfterSubmit(carryStartOdo)`로 시그니처 변경).
  ⑤ 대리운전 사유 필수화: 토글 on 시 사유 미입력이면 제출 차단 + 인라인 에러 노출(대차 차량 검증과 동일 패턴), placeholder를 좁은 입력창에서 잘리지 않도록 축약.
  ⑥ "제출 후에도 당일 중 관리자 수정요청 가능" 안내문구 삭제.
  ⑦ 전용차량 계약정보 오류 수정: 잘못 반영되어 있던 월대여료·계약시작일을 설계 확정본 값으로 복구(회장 2,198,000원/2024-11-21, 전무이사 2명 각 1,350,000원/2024-08-28·2024-12-30). 단, Firebase에 이미 잘못된 값이 저장되어 있다면 관리자 대시보드 "계약정보 관리" 모달에서 재저장 필요.
  ⑧ 명언 영역을 헤더에서 제거하고, 최종 운행기록 제출 완료 시 뜨는 확인 팝업(`#submitConfirmOverlay`) 상단으로 이동 — 제출할 때마다 명언을 새로 무작위 선택해 표시, 인물명 클릭 시 구글 검색은 기존과 동일하게 유지. 기존 `pickRandomQuote()`는 `renderRandomQuoteInto()` + `openSubmitConfirm()`/`closeSubmitConfirm()`으로 재구성.
  | 변경: dedicated-driver-input.html(CSS 헤더 그리드·date-fmt·calendar-picker-indicator·ded-confirm-* 신규, HTML 헤더 구조/TRIP 필드 순서/대리운전 에러 마크업/제출확인 팝업 마크업 변경, JS resetFormAfterSubmit()/switchVehicle()/refreshHoegjangLayout()/enterDepartPhase()/submitLog() 수정, prefillStartOdoFromHistory()/renderRandomQuoteInto()/openSubmitConfirm()/closeSubmitConfirm() 신규, pickRandomQuote() 삭제), dedicated-admin-dashboard.html(VEHICLES 계약정보 기본값 수정)

## 2026-08-07 (3)

- 전용차량 두 화면 모바일 최적화 및 다수 버그 수정 일괄 반영.
  ① 페이지 전반 롱프레스 시 텍스트 선택/콜아웃 메뉴 방지(input/textarea/select는 예외), 가로 스크롤 방지(`overflow-x:hidden`), 관리자 대시보드 상단바 좁은 화면 줄바꿈 처리.
  ② 기사님 입력화면 헤더 재구성: 첨부된 슬로건 이미지를 GENESIS 워드마크와 같은 너비로 위에 쌓고 옆에 "EXECUTIVE VEHICLE LOG" 텍스트 배치, 좌측 높이 증가에 맞춰 우측 사업장명(24→29px)·차량번호 칩(19→23px) 확대, 차량번호 칩 테두리를 연한 회색(`--ded-line`)에서 베이지(`--ded-beige`)로 강화.
  ③ 회장차 KSA직원 모드 선택 시 운행자명 입력창을 숨기지 않고 항상 노출하되 기본값('이왕희')만 지워 직접 입력받도록 변경(수행기사 모드 복귀 시 비어있으면 기본값 복원).
  ④ 운행기간 날짜 입력: 네이티브 달력 피커는 유지하면서 표시 텍스트만 YY-MM-DD 형식 오버레이로 전환(브라우저 로케일 포맷 YYYY. MM. DD. 잘림 문제 해결).
  ⑤ 명언 영역: 출처 미확인 note 문구 노출 제거, 명언 문구 자체는 클릭 불가로 전환하고 인물명에만 밑줄+클릭 시 해당 인물 구글 검색 기능 분리 적용.
  ⑥ 전무이사·KSA직원 모드에서 출발지/시작시각 입력창과 "출발 등록 저장" 버튼이 잘못 나타나던 버그 수정 — 차량/모드를 빠르게 전환할 때 이전 `checkQrPhase()` 비동기 응답이 늦게 도착해 화면을 덮어쓰는 레이스컨디션이 원인이었으며, 시퀀스 번호 기반 가드(`qrPhaseCheckSeq`)로 지연 응답을 무효화하도록 수정.
  ⑦ QR URL의 차량번호 노출 문제 해소 — `VEHICLES`에 임의 12자리 hex `token` 필드 추가, QR 링크를 `?plate=차량번호`에서 `?t=토큰` 방식으로 전환(구버전 QR 호환을 위해 `?plate=`는 폴백으로만 유지).
  ⑧ 전용차량 대시보드에 실 계약정보 반영 착수 — 차량별 `contractStartDate`(계약시작일) 필드 추가, "📋 계약정보 관리" 버튼/모달 신규(Firebase `dedicated-fleet-data/contracts`에 저장), 계약시작일 기준 총대여료 누계를 자동 계산해 상단 통계·차량별 카드에 표시. "⬇ 엑셀내보내기" 버튼 신규(SheetJS, 운행기록/계약·대여료요약 2개 시트).
  | 변경: dedicated-driver-input.html(CSS user-select/overflow-x/헤더·plate-chip/date-field 오버레이/quote-person 신규, JS KSA_SLOGAN_MARK 상수·setHoegjangMode()/refreshHoegjangLayout() 재작성·checkQrPhase() 시퀀스가드 추가·formatYYMMDD()/syncDateDisplays() 신규·pickRandomQuote() 재작성·applyQrLock() 토큰 지원, VEHICLES에 token 필드 추가), dedicated-admin-dashboard.html(xlsx 스크립트 추가, CSS user-select/overflow-x/topbar wrap/contract-row 신규, VEHICLES에 token·contractStartDate 필드 추가, fbPut()/loadContractsFromFirebase()/monthsElapsed()/totalRentalFor() 신규, openContractModal()/closeContractModal()/saveContracts()/exportTripsExcel() 신규, renderStats()/renderCards() 계약정보 반영하도록 수정, openQrModal() 토큰 기반 URL로 변경, #dedContractOverlay 모달 HTML 신규)

## 2026-08-07 (2)

- 회장차(177호1673) 이용자 구분 및 출발/도착 QR 이중화, 운행기간 달력 선택, 내 운행기록 확인/수정, 명칭 통일 등 전용차량 기사님 입력화면 고도화. ① 헤더 모델명에서 "/기본 4WD AT" 문구 삭제(제네시스 로고 우측에는 기존과 동일하게 협회명·차량번호만 노출, 전무이사차량과 동일 레이아웃). ② 회장차 화면 상단에 "🚗 수행기사 / 👤 KSA직원" 토글 신규 추가: KSA직원 선택 시 운행자명 입력을 숨기고(제출 시 driver='KSA직원' 자동 기록) 출발/도착지·시각·근태 블록을 숨겨 전무이사 입력화면과 동일한 레이아웃으로 전환. ③ 회장차+수행기사 모드 전용으로 출발/도착 QR 이중화 구현(QR 1개 재사용, 수행기사 OJT 교육으로 당일 출발시 1회·도착시 1회 스캔): 페이지 진입 시 Firebase `dedicated-fleet-data/vehicles/{plate}/dailyState/{오늘날짜}` 조회해 출발기록 유무로 출발/도착 단계 자동 판별 → 출발 단계에서는 출발지·시작시각·시작계기판만 입력받아 dailyState에 부분 저장(운행기록 미생성), 도착 단계에서는 도착지·종료시각·종료계기판·주유비 등을 입력받아 dailyState와 병합해 최종 운행기록(trips)으로 저장 후 dailyState 삭제. ④ 시작 시각/종료 시각 입력 시(자동입력 포함) 근로 시작/종료 시간에 동일 값 즉시 연동(oninput 연결, syncWorkTime()). ⑤ 운행기간 입력을 숫자 마스킹 텍스트input에서 `<input type="date">` 달력 선택으로 전환(전 차량 공통). ⑥ 하단에 "📋 내 운행기록 확인/수정" 패널 신규 추가 — 해당 차량 최근 10건을 Firebase에서 불러와 목록 표시, 항목 클릭 시 해당 기록 전체를 폼에 불러와 수정 후 재저장(trips 배열 해당 인덱스 덮어쓰기, submittedAt 보존·editedAt 기록), 상단에 수정중 배너와 취소 버튼 제공. ⑦ '전무(본인)' 명칭을 '전무이사(본인)'로, 프리뷰 전환용 셀렉트 옵션의 '전무차'를 '전무이사차'로 통일(dedicated-admin-dashboard.html의 VEHICLES role도 동일하게 통일) | 변경: dedicated-driver-input.html(HTML: #hoegjangModeBar/#qrPhaseBanner/#driverNameRow/#myRecordsBtn·#myRecordsPanel·#myRecordsList/#editBanner 신규, 운행기간 input을 type=date로 변경, CSS .ded-mode-toggle/.ded-mode-btn/.ded-qr-phase-banner/.ded-myrecords-*/.ded-edit-banner 신규; JS: switchVehicle() 재작성, setHoegjangMode()/refreshHoegjangLayout()/checkQrPhase()/enterDepartPhase()/enterArrivePhase()/todayIso()/nowHHMM()/syncWorkTime()/toggleMyRecords()/loadMyRecords()/startEditRecord()/cancelEditMode() 신규, submitLog() 출발/도착/수정 분기 처리로 전면 재작성, initDates() type=date 대응, VEHICLES.hoegjang.modelFull 문구 삭제, role 전무이사 통일, formatDateMask()/maskedDateToIso() 제거), dedicated-admin-dashboard.html(VEHICLES role 전무이사 통일)
- 전용차량 관리자 대시보드에 QR/링크 발급 기능 추가: 기존에는 관리자 대시보드만 볼 수 있고 기사님 입력 페이지(dedicated-driver-input.html) URL을 확인할 방법이 없었음. 각 차량 카드에 "📱 QR / 링크 보기" 버튼을 추가해, 클릭 시 index.html의 QR 발급 기능(openQrModal 등)과 동일한 패턴으로 QRCode.js 기반 QR코드를 생성. QR은 `dedicated-driver-input.html?plate=차량번호` URL을 담아 스캔 시 해당 차량으로 자동 고정(기존 구현한 applyQrLock 활용). 모달에서 링크 복사/새 탭 열기/인쇄(카드 규격 63.25×90mm, 공용차량과 동일)/PNG 저장 지원 | 변경: dedicated-admin-dashboard.html(qrcodejs 스크립트 추가, DEDICATED_APP_URL 상수 신규, #dedQrOverlay 모달 HTML 신규, openQrModal()/closeQrModal()/copyDriverLink()/openDriverLink()/printQrDedicated()/downloadQrDedicated() 신규, renderCards()에 QR 버튼 추가, CSS .qr-btn/.ded-qr-* 신규)
- 전용차량 두 화면(dedicated-driver-input.html, dedicated-admin-dashboard.html)의 프로토타입 상태(정적 데모 데이터) 해소 — Firebase 실데이터 연동. index.html과 동일한 Firebase 프로젝트/익명인증 방식(firebase-app-compat, firebase-auth-compat, REST API fbGet/fbSet)을 적용하되, 공용차량 데이터(fleet-data)와는 완전히 분리된 별도 노드 `dedicated-fleet-data/vehicles/{차량번호}/trips`를 사용. ① 기사님 입력화면: submitLog()를 async로 전환해 제출 시 최신 데이터를 재조회·병합 후 Firebase에 저장(동시 제출 유실 방지), 실패 시 에러 토스트, 성공 시 폼 초기화, 운행기간/계기판 최소 검증 추가. ② QR 잠금(`?plate=` 차량번호 파라미터) 신규 구현 — URL 파라미터와 일치하는 차량으로 자동 고정하고 PREVIEW 전환 UI 숨김(실사용 QR코드 부착 시나리오 대응). ③ 관리자 대시보드: 정적 TRIPS/monthDays/monthKm 목데이터를 제거하고 Firebase에서 실시간 조회해 이번 달 운행일수·주행거리를 동적 계산, 로그인 시 자동 로드 + ⟳ 새로고침 버튼 추가, 로드 실패 시 배너 표시. ACCESS_LOG(접속기록)는 저장 기능이 없어 데모 데이터로 유지(범위 밖, 별도 요청 시 진행) | 변경: dedicated-driver-input.html(Firebase 설정/인증/fbGet·fbSet 신규, applyQrLock() 신규, submitLog() 전면 재작성, collectPeriods()/maskedDateToIso()/showToast()/resetFormAfterSubmit() 신규), dedicated-admin-dashboard.html(Firebase 설정/인증/fbGet 신규, loadTripsFromFirebase()/monthlyStatsFor()/refreshDashboard() 신규, attemptAuth() async 전환, renderCards() 동적 통계 적용, HTML #refreshDataBtn 신규)
- 늦은입력 자동보정 로직에 날짜 검증 보강: 시작거리가 겹치는 것(수치 조건)만으로는 자동보정하지 않고, A의 운행기간 마지막 날(dateTo, 없으면 dateFrom)이 B의 시작일(isoDate)보다 이후이면(=시간 순서가 맞지 않으면) 자동보정 대상에서 제외하고 "확인필요" 경로로 전환하도록 수정. 시작거리 우연 일치 + 날짜 역전 조합(오타 등 다른 오류 가능성)에 자동보정이 잘못 실행되는 것을 방지 | 변경: resolveLateEntryInsert()(dateOrderOk 조건 추가), notifyLateEntryAdjustment()/openVehicle()(확인필요 안내문구를 거리역전·날짜순서 두 사유 모두 아우르도록 일반화)
- 이전 사용자(A)가 QR 운행정보 입력을 깜박해 다음 사용자(B)가 먼저 입력하면 두 사람분 거리가 B의 기록 한 건에 합산되는 문제를 자동으로 바로잡는 기능 추가. 평균거리 비교 방식은 공용차량 특성상(사용자마다 운행거리가 제각각) 의미가 없다고 판단해 채택하지 않고, 실제 시작/종료거리 체인이 겹치는 지점을 직접 찾아 보정하는 방식으로 구현: ① A가 뒤늦게 입력하면, A의 시작거리와 동일한 시작거리를 가진 기존 B의 기록을 찾아 B의 시작거리를 A의 종료거리로 자동 갱신하고 B의 주행거리를 재계산(원본 시작거리·주행거리는 originalStartOdo/originalDistance로 보존 — 무손실 원칙), ② 자동 보정 시 B의 기록에 "🔧 자동보정됨" 배지 표시(마우스오버 시 보정 전 값 확인), ③ A의 종료거리가 B의 종료거리 이상이라 자동 보정 시 거리가 역전되는 경우는 값을 그대로 두고 A의 기록에 "⚠ 확인필요" 배지만 표시(관리자 수동 확인 유도), ④ 자동보정 또는 확인필요 건이 발생하면 기존 점검요망 알림과 별도의 EmailJS 이메일을 관리자에게 발송(어느 기록이 어떻게 보정됐는지 상세 포함) | 변경: resolveLateEntryInsert()(신규), notifyLateEntryAdjustment()(신규), doSubmit()(트립 저장 시 체인 겹침 판정·보정 호출, 알림 호출), openVehicle()(운행기록 표 자동보정/확인필요 배지), CSS(.lateadjust-badge/.lateconflict-badge 신규)
- 전용차량(회장차·전무차 2대) 운행정보 대시보드/기사님 입력화면 신규 연동. 두 화면은 공용차량 시스템과 완전히 분리된 별도 디자인 언어(제네시스 톤 블랙·베이지, DEDICATED-VEHICLE-DESIGN-GUIDE.md 참조)로 제작되어 index.html과 별개 파일(dedicated-admin-dashboard.html, dedicated-driver-input.html)로 유지하고, index.html에는 관리자 상단 툴바 진입 버튼만 추가(새 창으로 열림). 열람전용 URL(전체/지역별)에는 화이트리스트 방식(VIEWER_ALLOWED_TOOLBAR_BTN_IDS)에 의해 신규 버튼이 자동으로 노출되지 않음(추가 조치 불필요) | 변경: HTML(#dedicatedVehicleBtn 신규), 신규 파일 dedicated-admin-dashboard.html/dedicated-driver-input.html 추가

## 2026-08-06

- "사업장별 차량 가동율 운행거리 비교차트" 섹션이 접힌 상태에서도 헤더의 가동율/운행거리·사업장별/차량별 전환 버튼이 계속 노출되던 버그 수정: 섹션이 접혔을 때는 해당 버튼들도 함께 숨기고 펼쳤을 때만 노출되도록 변경 | 변경: CSS(.section-head:has(+ .section-body.collapsed) .month-controls 신규)

## 2026-08-05

- 위 1회성 복구 도구(🛠 usageDates 복구(1회성)) 사용 완료(69건 복구 확인) 후 제거: 관리자 툴바 버튼(#repairUsageDatesBtn) 및 computeCorrectUsageDates()/auditUsageDatesDrift()/repairUsageDatesDrift() 함수 삭제. iso() 자체의 수정(localDateKey 기반)은 재발 방지를 위해 계속 유지 | 변경: HTML(#repairUsageDatesBtn 삭제), 위 3개 함수 삭제
- ★가동율 계산 오류 버그 수정(중요): iso() 함수가 UTC 변환(toISOString())을 사용해 KST 자정 기준 Date를 하루 이른 날짜로 잘못 변환하던 버그를 수정. 이 버그는 doSubmit()(일반 QR 제출)·saveTripEdits()(관리자 수정)·saveUserEdits()(본인수정)·applyTripRecordImport()(전체기록 업로드) 등 운행일자를 생성하는 모든 경로에 존재했으며, isoDate/dateTo(화면 표시용)는 정상 저장되지만 usageDates(가동율 계산용)만 하루 이르게 저장되어 화면에 보이는 날짜는 맞는데 가동율만 실제보다 낮게 계산되는 현상이 있었음(발견 계기: 차량 183호5250 가동율이 50%로 표시되어 역추적, 8/3·8/5 이틀 운행이면 66.7%가 나와야 하나 8/3이 usageDates 계산상 8/2(일요일)로 밀려 업무일에서 제외됨). iso()를 localDateKey()와 동일한 로컬(KST) 기준 계산으로 교체해 모든 호출부를 한 번에 정상화. ② 기존에 이미 잘못 저장된 usageDates를 복구하는 1회성 관리자 도구(🛠 usageDates 복구(1회성)) 신규 추가 — isoDate~dateTo 기준으로 재계산 후 어긋난 건수만 점검·확인(confirm)받아 저장, 복구 완료 후에는 버튼/함수 제거 가능 | 변경: iso()(localDateKey 기반으로 교체), computeCorrectUsageDates()/auditUsageDatesDrift()/repairUsageDatesDrift()(모두 신규), HTML(#repairUsageDatesBtn 신규)
- "사업장별 차량 가동율 운행거리 비교차트"에서 사업장 막대를 눌러 펼친 소속 차량 상세 목록 개선: ① 차량번호 우측에 차종명(그랜저/소나타/아반떼) 병기, ② 기존에는 가동율·운행거리 값 기준으로 정렬되어 차종이 뒤섞여 보이던 것을 차종 정렬원칙(그랜저>소나타>아반떼, 동일 차종은 차량번호순)으로 통일 — 가동율/운행거리 두 지표 모두 동일하게 반영. 병기 텍스트가 들어갈 여유 확보를 위해 사업장별 모드 라벨 폭도 소폭 확대 | 변경: renderMonthlyCompareChart()(subVehicles 정렬 기준, 소속 차량 라벨, labelW)
- 차종 정렬 규칙(사업장→차종[그랜저/소나타/아반떼순]→차량번호) 적용 범위 확장: ① 엑셀 내보내기(exportToExcel)의 차량 정렬 기준에 기존 modelOrder()가 누락되어 있어 사업장 내에서 차종 순서가 뒤섞여 보이던 문제 수정(전체차량현황·전체운행기록·월별가동율 시트 모두 동일 정렬 반영), ② 1~7월 수기기록 업로드 샘플양식(downloadManualMonthlyTemplate)에 '차종' 열이 없던 것을 추가(참고용 표시 전용, 파싱 로직 미변경)하고 정렬도 동일 기준으로 통일, 예시행 2건에도 차종 값 반영 | 변경: exportToExcel()(plates 정렬), downloadManualMonthlyTemplate()(metaCols/plates 정렬/rows/example1,2/열폭)
- ① 지역구분별 가동현황 표 "운행건수" 헤더의 "(개인사용제외)" 부기 설명 삭제(단순 표기로 환원), ② 상단 요약카드(statStrip) "총 누적 운행거리"·"누적 운행 건수"·"누적 주유비" 3개 카드에 개인사용(isPersonal) 누적 데이터를 각 카드 우측에 작게 병기(예: "개인 1,234km") — 별도 카드 신설 대신 기존 카드 내 값 옆에 표시하는 방식으로 결정. 출퇴근사용(isCommute)은 개인사용과 별개 항목이라 이번 병기 대상에서 제외(필요 시 기존 "운행자별 현황" 표의 개인사용건수/출퇴근사용건수 컬럼에서 확인 가능) | 변경: renderRegionSummary() 헤더 텍스트, renderStats()(personalDist/personalFuel/personalTrips 집계 추가)

## 2026-08-04

- 대시보드 상단 요약카드(총 누적 운행거리·누적 주유비)와 차량별 카드(주행거리·주유비)를 업무용 기준(개인사용 isPersonal·출퇴근사용 isCommute 제외)으로 집계하도록 변경 — 대시보드가 업무용 차량관리 목적임을 반영, 가동율 계산과 동일 기준으로 통일. 차량상세 모달·엑셀 내보내기(총괄자료)는 기존과 동일하게 개인/출퇴근사용 포함 전체 데이터 유지(법인세 증빙 등 총괄자료 용도) | 변경: renderStats(), vehicleStatsOf()(businessOnly 파라미터 신규), vcardHtml()
- "사업장별 차량 가동율 운행거리 비교차트"·"월별 가동율 및 운행거리" 표·차량 상세 모달·엑셀 내보내기(월별가동율 시트)에서 연평균 가동율·운행거리가 실제보다 낮게 표시되던 버그 수정: 기존 monthlyUtilForPlate()가 아직 도래하지 않은 미래 월(예: 8월 현재 시점의 9~12월)도 rate/distance를 0으로 채워 반환했는데, 각 화면의 "연평균" 집계 로직이 이 0값을 그대로 평균에 포함시켜(예: 8월 한 달만 실적이 있어도 12개월로 나눠짐) 실제 값보다 크게 축소된 수치가 표시됨(예: 경남지역본부 8월 평균 308km/대 → 화면엔 26km로 표시). monthlyUtilForPlate()에 futureMonth 플래그를 추가해 미래 월을 beforeService(차량개시일 이전)와 동일하게 "데이터 없음"으로 표시하고 모든 연평균 집계에서 제외하도록 수정 | 변경: monthlyUtilForPlate()(futureMonth 플래그 신규), monthCellHtml()(futureMonth 인자 추가), renderMonthly()(validMonths 필터), renderMonthlyCompareChart()(branchSummary/vehicleSummary 집계 필터), openVehicle()(월별 가동율 미니표 noData 조건), exportToExcel()(월별가동율 시트 validMonths/noData 조건)
- (위 항목 보강) 실제 운행기록이 단 한 건도 없는 달(수기기록 미입력 포함, 예: 시스템 실사용 개시 전인 1~7월)도 "0%/0km"가 아니라 "미입력(데이터없음)"으로 간주해 연평균 집계에서 제외하도록 수정. monthlyUtilForPlate()에 해당 월 운행기록 0건 여부를 나타내는 noData 필드를 추가하고, 비교차트/월별표/모달/엑셀 4개 소비처 모두 beforeService·futureMonth와 동일하게 이 경우도 함께 제외 | 변경: monthlyUtilForPlate()(noData 필드 추가), monthCellHtml()(noData 인자 추가), renderMonthly(), renderMonthlyCompareChart(), openVehicle(), exportToExcel()
- QR 스캔으로 진입 시 사업장/차량번호 임의 변경 방지: URL의 ?plate= 파라미터로 사업장·차량이 자동선택된 경우, 두 선택창(사업장 선택/차량번호 선택)을 비활성화(disabled)하고 "🔒 QR 스캔으로 연동된 사업장·차량입니다" 안내문구를 노출해 QR로 지정된 것과 다른 차량으로 잘못 전환·제출되는 것을 방지. 임시저장(초안) 복원 시에도 QR로 잠긴 차량과 다른 차량의 초안이면 복원 배너를 띄우지 않도록 하여 잠금이 우회되지 않게 함(초안 데이터 자체는 삭제하지 않고 유지). 관리자 대시보드 등 QR을 거치지 않은 경로는 영향 없음(선택창 계속 활성 상태 유지) | 변경: proceedEnterUserMode()(QR 진입 시 잠금 함수 호출 추가, checkDraftBanner() 호출을 잠금 판정 이후로 이동), lockVehicleSelectionForQr()(신규), checkDraftBanner()(잠긴 차량과 다른 초안이면 배너 표시 스킵), exitToRole()(역할 종료 시 잠금 해제 및 초기화), CSS(.plate-select:disabled 신규), HTML(#qrLockNote 신규)
- 수기기록(1~7월) 업로드 양식에 연도 중 재배치(소속 변경) 반영 기능 추가. ① 양식에 "지역구분"·"조정배치일자(선택)"·"사유(선택)" 열 신규 추가 — 연도 중간에 소속이 바뀐 차량은 같은 차량번호로 행을 나눠(구간별) 입력, ② 지역구분+조정배치일자가 함께 기재된 행은 업로드 시 자동으로 해당 차량의 "재배치 이력"에도 반영(날짜 오름차순 적용, 동일 일자+동일 소속 중복 방지), ③ 월별 가동율 데이터(manualMonthly)에 그 달 기준 지역구분을 함께 저장 — 차량 상세보기의 월별 가동율 표에서 현재 소속과 다른 달은 🔀 표시로 구분(마우스오버 시 당시 소속 확인), ④ 기존 "재배치 이력" 관리자 입력 기능(차량 상세보기)에 재배치 사유 입력을 필수 항목으로 추가, 이력 표시에도 사유 함께 노출, ⑤ 양식에 "작성법" 안내 시트 신규 추가 | 변경: pushBranchReassignment()(신규, changeBranch()/handleManualMonthlyUpload() 공유 로직), changeBranch()(사유 필수 검증 추가), downloadManualMonthlyTemplate()(열 추가·작성법 시트·예시 2행으로 확장), handleManualMonthlyUpload()(plate별 행 그룹핑 후 재배치 적용·월별 branch 태깅), monthlyUtilForPlate()(branch 필드 반환 추가), openVehicle()(재배치 이력에 사유 표시, 재배치 사유 입력란 신설, 월별 가동율 미니표 🔀 표시), triggerManualMonthlyUpload()(안내문구 갱신)
- "📊 엑셀 업로드(수기기록)" 버튼에 샘플 양식 다운로드 기능 추가 — 연도 입력 배너에 "📥 샘플 양식 다운로드" 버튼을 신설하여, 현재 등록된 활성 차량번호가 채워지고 1~7월 가동율(%)·거리(km) 열이 빈칸으로 준비된 엑셀(예시행 포함)을 즉시 내려받아 업로드 서식을 미리 확인할 수 있도록 함. 기존 업로드 파싱 로직 자체는 변경 없음 | 변경: downloadManualMonthlyTemplate()(신규), triggerManualMonthlyUpload()(배너 안내문구·버튼 추가)
- 엑셀 내보내기 서식 개선 + 전체운행기록 엑셀 업로드(복원/병합) 기능 신규 추가. ① 전체운행기록·개인사용현황 시트의 "일자" 단일열(예: "7/31~3"처럼 월이 바뀌면 잘못 표기되던 문제 포함)을 시작일자/종료일자 두 열로 분리, ② 모든 날짜열(계약시작일/종료일, 시작일자/종료일자, 최근운행일 등)을 텍스트가 아닌 실제 Date 타입 셀(yy-mm-dd 서식)로 저장, ③ 대여료·운행건수·주행거리·주유비 등 숫자열에 천단위 구분(#,##0) 서식 적용(신규 excelDateCell()/applyCellFormats() 헬퍼로 시트별 일괄 처리), ④ 관리자 툴바에 "🚗 전체기록 업로드" 버튼 신규 추가 — [엑셀 내보내기]로 받은 파일의 '전체운행기록' 시트만 인식하여, 이미 데이터가 있는 차량+일자 조합은 건너뛰고 없는 일자만 새 운행기록으로 추가(덮어쓰기 없음, 반영 전 확인 팝업 표시). 기존 "📊 엑셀 업로드"는 1~7월 수기기록 전용 별개 기능이라 이름에 "(수기기록)"을 덧붙여 구분(월별가동율 시트 반영은 이번 범위 제외, 추후 별도 요청 예정) | 변경: excelDateCell()/applyCellFormats()(신규), exportToExcel()(ws1~ws6 서식/열 구성), openTripRecordImportModal()/handleTripRecordImportFromModal()/applyTripRecordImport()/parseUploadDateCell()/existingDateSetForPlate()/dateRangeIntersects()(모두 신규), HTML(#tripRecordUploadBtn 신규, #manualUploadBtn 라벨 수정)
- 차량 상세 모달 3건 폰트/표시 조정: ① 계약기간 표시를 YYYY-MM-DD → YY-MM-DD(shortYMD())로 축약하고 옆 다른 통계값(총 주행거리 등)과 동일한 폰트 크기로 통일(개별 font-size:14px 오버라이드 제거), ② "건별 운행거리 추이" 스파크라인의 X축(월)·Y축(수치) 라벨 폰트를 9px→7px로 축소해 위쪽 "월별 가동율" 미니표 대비 과도하게 커 보이던 균형 조정, ③ "월별 가동율" 미니표(.mini-month-cell) 값 폰트를 9px→11px로 확대 | 변경: openVehicle()(계약기간 표시, sparkGridSvg/sparkMonthGridSvg font-size), CSS(.mini-month-cell)
- "사업장별 차량 가동율 운행거리 비교차트"의 '차량별' 보기 라벨 표기 개선: 차량번호만 표시하던 것을 "사업장약칭 차량번호 차종"으로 확장 (예: "대전세종충남 231호4132 아반떼"). 사업장명은 "○○지역본부"/"○○지부" 접미사를 생략하고 앞 지역명칭만 표시(신규 함수 branchShortLabel()), "국가기술표준원(파견)"은 "국표원"으로 단축. 차종은 기존 modelShort() 재사용(그랜저/소나타/아반떼). 라벨 폭 부족 방지를 위해 '차량별' 모드일 때만 labelW를 112→190으로 확대 | 변경: renderMonthlyCompareChart(), branchShortLabel()(신규)
- "사업장별 차량 가동율 운행거리 비교차트" 개선 3건: ① 사업장 라벨 폰트를 12px→11px로 소폭 축소해 "대전세종충남지역본부" 등 긴 사업장명 좌측 앞글자가 잘려 보이던 문제 해결, ② 막대 클릭 동작을 기존 "해당 사업장만 강조"에서 "해당 사업장 소속 차량별 가동율/운행거리를 막대 바로 아래에 펼치기(재클릭 시 접기)"로 변경(순위 정렬로 강조 기능의 실효성이 낮다는 피드백 반영), ③ 상단 탭에 '사업장별'/'차량별' 보기 전환 버튼 신규 추가 — '차량별' 선택 시 전체 차량(46~47대)을 사업장 구분 없이 연평균 기준 1등~꼴찌 flat 순위로 나열(색상은 소속 사업장 색상 유지, 차량번호·막대 클릭 시 하단 공용차량 현황으로 이동) | 변경: renderMonthlyCompareChart()(bodySvg 동적 높이 계산으로 재작성, vehicleSummary 신규 집계), mccGroupBy/mccExpandedBranch(신규, 기존 mccHighlight/toggleMccHighlight() 대체), setMccGroupBy()/toggleMccBranchExpand()(신규), setMccMetric()(그룹 전환 시 확장 상태 초기화 추가), HTML(.mcc-btn-divider 및 사업장별/차량별 버튼, #mccCaption id 추가), CSS(.mcc-groupby-btn, .mcc-btn-divider 신규)
- 공용차량 현황 카드(차량 상세 모달) 내 "월별 가동율" 1~12월 미니표(.mini-month-row, 카드 가로폭 전체 사용)와 아래쪽 "건별 운행거리 추이" 스파크라인(.sparkline-wrap, max-width:640px)의 x축 위치가 서로 어긋나 보이던 문제 수정: 미니표는 기존 가로폭(카드 전체)을 그대로 유지하고, 대신 폭이 좁은 스파크라인 쪽을 margin:auto로 카드 내 가운데 정렬해 시각적 균형을 맞춤(스파크라인 SVG 크기·비율은 기존과 동일, 변경 없음) | 변경: CSS(.sparkline-wrap)

## 2026-07-26

- 제출완료 팝업 2줄 표시(차량·건수 / 기간 분리), 완료 팝업·토스트 한글 keep-all 줄바꿈 적용 | 변경: .done-modal-msg, .submitted-notice p, showSubmitSuccess(), rangeMsg(라인 ~4234)
- 내 제출 기록 조회: 조회기간 미지정 시 최신 5건만 표시, 조회기간은 최대 3개월까지만 허용 | 변경: loadUserEditable() (라인 ~4493)
- 관리자 대시보드 '개인사용 현황' 제목 → '주말 및 공휴일 개인사용 현황'으로 변경, (가동율 미반영) 문구 추가 | 변경: #personalUseWrap 상단 section-head (라인 ~913)
- 10개 지역본부별 열람전용 링크(?view=readonly&r=토큰) 신설, 지역외 정보 비노출 | 변경: REGION_GROUPS, applyRegionViewerFilter(), openRegionUrlModal(), copyRegionUrl(), #regionUrlBtn

## 2026-07-27

- 개별 QR 선택 인쇄 시안을 QR 일괄 PDF 카드 규격(63.25mm x 90mm, QR 49.5mm)과 동일하게 mm 단위로 통일 | 변경: printQr()
- 지역본부별 열람URL 모달, 데스크탑에서 넓은 .modal 기본폭에 짧은 목록이 들어가 우측 여백이 크게 보이던 문제 수정 | 변경: .region-url-list, .modal:has(.region-url-list), openRegionUrlModal()

## 2026-07-28

- 운행기록 삭제 버튼이 확인 없이 즉시 삭제되던 문제 수정, 임시저장 삭제·운행 입력행 삭제(입력값 있을 때)에도 확인 팝업 추가 | 변경: deleteTrip(), clearDraft(), removeTripRow()

## 2026-07-29

- 관리자 로그인에 이메일 OTP 2차 인증 추가(비밀번호 확인 후 관리자 이메일로 6자리 코드 발송, 5분 유효) | 변경: #adminOtpWrap, tryAdminLogin(), sendAdminOtp(), verifyAdminOtp(), resendAdminOtp(), cancelAdminOtp(), completeAdminLogin()
- OTP 화면에 "이 기기에서 30일간 인증코드 생략" 체크박스 추가, 체크 시 신뢰 기기로 등록되어 다음 로그인부터 OTP 생략(서버측 만료시간 기준 검증) | 변경: #trustDeviceChk, isDeviceTrusted(), trustThisDevice(), generateDeviceId(), tryAdminLogin(), verifyAdminOtp(), cancelAdminOtp(), exitToRole()

## 2026-07-30

- 공공데이터포털 API키 없이 국경일/대체공휴일 자동 갱신 기능 추가: GitHub Actions(update-kr-holidays.yml)가 Nager.Date 무료 API에서 연 1회+ 공휴일을 가져와 Firebase(kr-holidays-remote)에 기록, 앱은 로드 시 이를 읽어 기존 수기 KR_HOLIDAYS(임시공휴일·선거일 등 예외 유지용)와 병합 | 변경: KR_HOLIDAYS_REMOTE, loadRemoteHolidays(), isHoliday(), loadData()
- 운행기간 날짜선택 네이티브 달력이 다크모드에서 어둡게 표시되던 문제 수정(항상 라이트 테마 강제), 달력 자체에 공휴일 표시는 브라우저 네이티브 UI 한계로 불가하여 대신 안내문구를 "업무일 기준 N일 가동율 반영"으로 축약하고 해당기간 포함 공휴일을 "공휴일 포함: M/D~M/D" 형식(연속일 구간 압축)으로 문구 뒤에 표기 | 변경: input[type="date"]{color-scheme:light}, formatHolidayRanges(), onDateRangeChange(), onDateFromChange(), #daterange-${id}
- 운행기간 1일(당일)인 경우에도 "업무일 기준 N일 가동율 반영" 안내문구 표기되도록 수정(기존엔 시작일=종료일이면 미표기), 종료일이 시작일보다 빠른 날짜로 선택되어 자동 보정될 때 사유를 알려주는 오류 안내문구(빨간색, 4초 후 자동 소멸) 추가 | 변경: onDateRangeChange(), #dateErr-${id}
- 관리자 OTP 화면 "이 기기에서 30일간 인증코드 생략" 체크박스가 모바일 등에서 탭해도 체크 표시가 보이지 않던 문제 수정: 전역 규칙(button,input,select,textarea{appearance:none})으로 네이티브 체크박스 렌더링이 제거되어 있었는데 :checked 상태의 대체 시각 표시가 없었음 → 기존 native-chk/check-icon 패턴과 동일하게 실제 input은 숨기고 형제 span(.otp-trust-icon)으로 체크 아이콘 표시(기능 로직은 변경 없음) | 변경: .otp-trust-label input[type="checkbox"], .otp-trust-icon, #trustDeviceChk
- ① 공휴일 매칭 버그 수정: isHoliday()가 UTC 기반 iso()를 써서 KST 자정 Date가 하루 전으로 밀려 매칭되던 문제(예: 2026년 광복절 대체휴일 8/17이 8/16·8/18로 잘못 표시) → 로컬 날짜 기준 localDateKey() 도입. ② 안내문구를 "업무일 기준 N일 가동율 반영됩니다./(공휴일 포함 : 명칭-날짜)" 2줄 형식으로 변경, 공휴일명 표기 추가(KR_HOLIDAY_NAMES 신규, 원격 데이터는 KR_HOLIDAYS_REMOTE_NAMES로 이름 보존). ③ 차량 선택 시 최초 생성되는 운행 카드(기본값 오늘~오늘)에서도 날짜를 직접 건드리지 않아도 안내문구가 바로 표시되도록 addTripRow()에서 onDateRangeChange() 즉시 호출 | 변경: localDateKey(), isHoliday(), holidayName(), KR_HOLIDAY_NAMES, KR_HOLIDAYS_REMOTE_NAMES, formatHolidayRanges(), onDateRangeChange(), onDateFromChange(), addTripRow(), #daterange-${id}
- ① 운행기간을 10일 이상(달력일수)으로 설정 시 몰아서 임의 입력하는 것을 방지하기 위해 종료일을 시작일+8일(최대 9일)로 자동 조정하고 사유 안내문구 표시. ② 선택 기간이 연휴 중간에서 끊겨도(예: 추석 9/24~26 중 9/25까지만 선택) 실제 공휴일명이 이어지는 한 선택기간 밖으로 확장해 연휴 전체 구간을 온전히 표시하도록 수정 | 변경: MAX_TRIP_RANGE_DAYS(신규), onDateRangeChange(), formatHolidayRanges()
- ① 가동율 계산에 개인사용(주말·공휴일) 건의 인접 업무일이 잘못 포함되던 버그 수정: calcUtilization()·monthlyUtilForPlate()가 isCommute만 제외하던 것을 isPersonal도 함께 제외하도록 수정(지역별 현황과 정책 일치). ② 미사용 dead function onDateFromChange() 제거(실제 경로는 onDateRangeChange()). ③ <b id="lastOdoVal"> 중복 id(5건) 제거(참조하는 코드 없어 id 속성만 삭제) | 변경: calcUtilization(), monthlyUtilForPlate(), onDateFromChange()(삭제), #lastOdoVal(id 삭제 5건)
- 실제운행정보입력 화면의 운행기간 안내문구가 개인사용/출퇴근사용 체크와 무관하게 항상 "업무일 기준 N일 가동율 반영됩니다"로만 표시되어 정책(①번 항목)과 불일치하던 문제 수정: 개인사용 체크 시 파란색 "개인사용(주말·공휴일) 건은 가동율에 반영되지 않습니다" 문구로, 출퇴근 선택 시 보라색 "출퇴근사용 건은 가동율에 반영되지 않습니다" 문구로 즉시 전환 표시(체크박스/버튼 클릭 즉시 반영, 날짜 재입력 불필요) | 변경: onDateRangeChange(), togglePersonalUse(), setCommuteDirection()
- 운행기간 최대 설정 일수 기준을 "달력일수 10일 미만(최대 9일)"에서 "업무일 기준 10일 이하(주말·공휴일 제외)"로 변경: 기간 내 주말·공휴일이 포함되어도 업무일수만으로 10일까지 허용하고, 초과 시 업무일 기준 10일째 날짜로 종료일 자동 조정 | 변경: MAX_TRIP_RANGE_DAYS(9→10), onDateRangeChange()

## 2026-07-31

- 임시저장 입력내역 삭제 시 확인(confirm) 팝업 재노출 문제로 팝업 제거 요청 반영 | 변경: clearDraft()
- 5초 이내 자동 소멸되던 오류·경고 안내문구 표시시간을 15초로 연장(운행기간 오류 4초→15초, 폼 입력 오류 5초→15초) | 변경: onDateRangeChange() #dateErr-${id} 타이머, showUserFormErr()
- "내 제출 기록 수정" 화면의 조회기간 date input(#searchDateFrom, #searchDateTo)이 회색 테두리(var(--line))+배경 미지정으로 클릭 가능한 입력창인지 구분이 잘 안 되던 문제 수정: 실제운행정보입력 화면의 운행기간 인풋과 동일한 톤(초록 테두리 var(--good) + 흰 배경)으로 변경, 크기(padding/font-size)는 기존 값 유지 | 변경: #searchDateFrom, #searchDateTo
- DT센터 주차안내 팝업의 카리프트 운영시간을 평일 07:30~21:00에서 07:00~20:00으로 변경 | 변경: openParkingModal() 카리프트 운행 정보 박스
- 기존 등록 차량 중 운행 기간 중간에 신규 배정/개시되는 차량(예: 183호5250, 26.5.12 개시)의 가동율이 개시 이전 기간까지 분모(전체 업무일)에 포함되어 부당하게 낮게 계산되던 문제를 위한 "차량개시일" 필드 신규 추가: 차량 상세 모달(관리자)에서 개시일 입력/해제 가능, 개시일 이전 월은 월별 가동율표·모달 미니셀·엑셀 내보내기에서 "–"(데이터없음)로 표시되고 연평균 계산에서 제외되며, 개시월은 개시일부터의 업무일만 분모로 반영 | 변경: monthlyUtilForPlate(), monthCellHtml(), renderMonthly(), openVehicle() 모달(branch-edit 신규 행, 미니 월별 셀), exportToExcel(), setServiceStartDate()(신규), clearServiceStartDate()(신규)
- ① 롯데렌터카 계약관리 엑셀 DB 반영: 46대 전체에 계약시작일·계약종료일(F/G열)과 월대여료(K열, 천원단위→원 환산) 필드 추가, 차량개시일(가동율 계산용)은 실제 신규개시 차량인 183호5250·181호6175 2대에만 한정 반영(나머지 44대의 2025-08-31은 일괄 재계약일로 판단해 미반영). 모달에 계약기간·월대여료 표시, 엑셀 차량현황 시트에 계약시작일·계약종료일·월대여료(원) 컬럼 추가. ② 지역구분 재배치 반영 시 재배치 일자를 함께 입력·기록하도록 개선(예: 181호6065 경기→강원 재배치 이력 관리): branchHistory 배열 신규 도입, 재배치 반영 모달에 날짜 입력란 추가, 이미 반영된 재배치를 소급 기록하는 경우(현재 소속과 동일 선택 시)에는 최초배정을 출발점으로 기록 | 변경: FLEET_REGISTRY(fee/contractStartDate/contractEndDate 필드 추가), loadData()·refreshDataFromStorage() 백필 로직, openVehicle() 모달(계약기간/월대여료 표시, 재배치일자 입력란, 재배치 이력 표시), changeBranch(), exportToExcel()
- 계약시작일=차량개시일이라는 확인에 따라, ①번 항목에서 183호5250·181호6175 2대로 한정했던 차량개시일(serviceStartDate)을 46대 전체에 계약시작일과 동일 값으로 반영(FLEET_REGISTRY 데이터만 수정, 로직 변경 없음) → 이제 44대의 2025-08-31도 가동율 계산 기준 개시일로 반영되어, 개시 이전 월은 월별 가동율표·엑셀에서 "–"(데이터없음) 처리됨 | 변경: FLEET_REGISTRY(serviceStartDate 46건 추가/일치화)
- 월대여료(fee) 단위 오류 수정: 롯데렌터카 원본 단가가 천원단위였는데 원단위로 그대로 반영되어 실제보다 10배 높게 표시되던 문제(예: 그랜저 5,280,000원→528,000원) → 46대 전체 fee 값을 1/10로 정정 | 변경: FLEET_REGISTRY(fee 46건 정정)
- QR 스캔 등 일반 접속 화면(역할선택 오버레이)에서 "관리자 대시보드" 버튼·로그인/OTP 폼이 항상 노출되어 운전자 입력 화면에 불필요한 요소로 보이던 문제 개선 → 해당 UI 전체를 신규 컨테이너(#adminEntryWrap, 기본 display:none)로 감싸 기본 화면에서 제거하고, 별도 진입 URL(?admin=1)로 접속했을 때만 노출되도록 변경. 운전자용 "차량 운행정보 입력" 버튼·운전중 조작금지 경고문구는 기존과 동일하게 유지 . 이에 따라 상단 안내문구 "사용 목적을 선택해 주세요"도 버튼이 1개(일반)/2개(admin=1) 모두에 어울리도록 "아래 버튼을 눌러 시작해 주세요"로 수정 | 변경: #adminEntryWrap(신규), roleOverlay 마크업, 하단 초기화 스크립트(admin=1 파라미터 체크 추가), 안내문구 텍스트
- 재배치 이력(branchHistory) 개별 항목 수정/삭제 기능 신규 추가: 기존에는 changeBranch()로 새 이력을 추가만 할 수 있어, 이미 기록된 이력의 날짜가 잘못된 경우 정정할 방법이 없었음(현재 소속을 재선택하면 새 이력이 중복 추가됨) → 관리자 모달 재배치 이력 각 항목에 날짜 입력란·저장 버튼·삭제 버튼(확인 팝업 포함) 추가 | 변경: openVehicle() 모달(재배치 이력 영역), saveBranchHistoryDate()(신규), deleteBranchHistoryEntry()(신규)
- ① showAdminToast() 저장 완료 안내가 statStrip 앞(배경 페이지)에 삽입되어, 차량 상세 모달(z-index:50)이 열려 있는 동안은 모달에 가려 실제로는 저장이 됐는데도 "반응 없음"처럼 보이던 버그 수정 → 모달 열림 여부와 무관하게 화면 최상단에 고정 표시(position:fixed, z-index:200)되도록 변경. ② 월대여료 단가 정정(FLEET_REGISTRY) 이후에도, 기존 백필 로직은 Firebase에 이미 저장된 fee 값(정정 전 잘못된 값 포함)은 건너뛰어 실제 반영이 안 되던 문제 → FLEET_REGISTRY 최신값으로 강제 덮어쓰는 1회성 관리자 유틸리티 resyncFleetFees() 및 "💰 월대여료 재동기화" 버튼 신규 추가 | 변경: showAdminToast(), resyncFleetFees()(신규), 관리자 툴바(resyncFeeBtn 버튼)
- 관리자가 운행기록을 수정할 때마다 마지막 수정시각을 기록하는 lastEditedAt 필드 신규 추가(최초 제출시각 submittedAt과 별개, 값은 매 저장 시 최신 시각으로 덮어씀), 엑셀내보내기 '전체운행기록' 시트에 '입력일시'(submittedAt)·'최종수정일시'(lastEditedAt) 2개 컬럼으로 노출 | 변경: saveTripEdits(), exportToExcel()
- "💰 월대여료 재동기화"(1회성 단가 정정용) 버튼을 제거하고 "📋 차량계약정보 관리" 버튼으로 교체: 지정 엑셀 양식(차량번호·차종·지역구분·계약시작일·계약종료일·월대여료·이전차량번호) 업로드로 계약정보 변경을 상시 반영할 수 있도록 개선. 기존 차량번호는 계약 연장(단가·계약기간 변경)으로 처리되어 contractHistory에 변경 전/후 값이 기록되고, 신규 차량번호는 등록으로 처리되며 '이전차량번호' 열을 채우면 반납되는 차량을 자동 운용중지 처리하고 replacedFrom/replacedBy로 상호 연결(차량 교체 시나리오, 대수 증감 모두 지원). 반영 전 변경 내역 확인 팝업 표시, 차량 상세 모달에 계약갱신·교체 이력 표시 | 변경: 관리자 툴바(resyncFeeBtn→contractMgmtBtn 버튼), resyncFleetFees()(삭제), openContractImportModal()(신규), downloadContractTemplate()(신규), handleContractExcelUpload()(신규), applyContractImport()(신규), openVehicle() 모달(계약/차량교체 이력 표시 영역)
- 신규 "📋 차량계약정보 관리" 버튼이 열람전용 URL(전체·지역별 공통)에도 그대로 노출되던 문제 수정. 근본 원인: applyViewerModeUI()가 "숨길 버튼 id"를 블랙리스트로 나열하는 방식이라 새 관리자 버튼을 추가할 때마다 id를 빠뜨리기 쉬웠음(반복되어 온 패턴) → 관리자 툴바(admin-topbar-actions)는 "허용할 버튼 id"만 나열하는 화이트리스트 방식(VIEWER_ALLOWED_TOOLBAR_BTN_IDS=['refreshBtn','exportExcelBtn'])으로 전환하여, 앞으로 툴바에 어떤 버튼이 추가되어도 명시적으로 허용하지 않는 한 열람전용 모드에서 자동으로 숨겨지도록 구조 변경. 툴바 밖의 차량목록 영역 버튼(차량추가/QR PDF)은 기존과 동일하게 개별 숨김 유지 | 변경: exportToExcel 버튼(id="exportExcelBtn" 부여), applyViewerModeUI(), VIEWER_ALLOWED_TOOLBAR_BTN_IDS(신규)

## 2026-08-01

- "내 제출 기록 수정" 화면의 이름검색 방식이 타인 이름을 알면 누구나 조회·수정 가능한 구조였던 보안 문제 개선: ① 제출 시 브라우저 기기별 임의 토큰(editToken)을 생성해 트립에 함께 저장, ② 본인수정 조회 시 이름이 일치해도 이 기기의 토큰이 함께 일치해야만(=제출 당시 사용한 바로 그 기기) 결과에 노출되도록 필터링, ③ 제출일(submittedAt) 기준 3일(USER_EDIT_WINDOW_DAYS)이 지난 기록은 본인수정 화면에서 제외하고 관리자 문의 안내로 전환(과거 데이터는 editToken이 없어 자동으로 이 규칙에 포함되어 별도 마이그레이션 불필요) | 변경: getDeviceEditToken()(신규), USER_EDIT_WINDOW_DAYS·EDIT_DEVICE_TOKEN_KEY(신규), doSubmit()(editToken 저장), loadUserEditable()(기기토큰·기간 필터링, 안내문구), #userEditWrap 안내문구
- "내 제출 기록 수정" 화면 안내문구가 "조회기간 지정 시에도 3일만 조회 가능"한 것으로 오인될 소지가 있어, 조회기간 지정 UI 자체를 제거하고 기기+제출일 기준 창을 3일→10일로 확대: ① #searchDateFrom/#searchDateTo 인풋과 "기간 초기화" 버튼 제거, ② loadUserEditable()에서 조회기간 검증·필터링 로직 제거, ③ USER_EDIT_WINDOW_DAYS 3→10 | 변경: USER_EDIT_WINDOW_DAYS, loadUserEditable(), clearUserEditDateRange()(제거), #userEditWrap 안내문구
- 위 변경 시 남아있던 "최신 5건만 표시" 건수 제한 제거: 10일 이내 기록은 건수 제한 없이 전부 표시(최신순 정렬만 적용) | 변경: loadUserEditable()
- 지역구분별 가동현황 표 오른쪽에 렌탈계약정보 3개 컬럼 추가: 계약개시일·계약종료일(YY-MM-DD, 지역 내 대수가 가장 많은 대표 계약기간 1건), 월대여료(원, 지역 내 전체 차량 합계, 천단위 구분) | 변경: shortYMD()(신규), renderRegionSummary()
- 변경이력 관리 방식을 CHANGELOG.md 분리 방식으로 전환: index.html 상단 블록에는 최근 항목만 남기고, 과거 전체 이력(2026-07-26~08-01, 36건)은 CHANGELOG.md로 이전 | 변경: 문서 구조(코드 변경 없음)
- 지역구분별 가동현황 표 UI 조정: ① 가동율(막대바+%)·총주유비 컬럼 우측정렬, ② 운행건수 헤더의 괄호 설명문구가 컬럼 폭을 과도하게 넓히던 문제 수정(설명문구 줄바꿈+최대폭 제한, 다른 표에는 영향 없도록 .region-table 범위로 한정) | 변경: CSS(.region-table td:nth-child(5), .region-table .util-bar-wrap, .region-table th .region-th-note)
- 월별 가동율 표에서 지역본부명·차량번호 클릭 시 하단 공용차량 현황의 해당 지역그룹/차량카드로 스크롤 이동하는 기능 추가(지역구분별 가동현황 표의 기존 지역본부 클릭 이동 기능과 동일한 사용성 제공) | 변경: renderMonthly()(클릭 핸들러 추가), scrollToVehicleCard()(신규), vcardHtml()(data-plate 속성 추가)
- 지역구분별 가동현황 표 UI 2차 조정: ① 운행건수 헤더 괄호설명 "당시소속 기준, 개인·출퇴근사용 제외"→"개인사용제외"로 축약(데스크탑에서 줄바꿈되어 어긋나 보이던 문제 해소, white-space:nowrap 적용), ② 월대여료(원) 컬럼 우측정렬 누락 수정, ③ 총주유비 컬럼에 우측 패딩 추가 및 가동율 막대를 우측정렬→가운데정렬로 변경해 두 컬럼이 붙어 보이던 문제 해소 | 변경: CSS(.region-table td:nth-child(5), .region-table td:nth-child(9)(신규), .region-table .util-bar-wrap, .region-table th .region-th-note), renderRegionSummary() 헤더 텍스트
- 지역구분별 가동현황 표 열 정렬 규칙 재정비: ① 차량대수·운행건수·총주행거리·가동율·계약개시일·계약종료일은 제목 포함 중간맞춤, ② 총주유비·월대여료는 제목만 중간맞춤(내용은 기존 우측맞춤 유지) | 변경: CSS(.region-table th:nth-child(2/3/4/6/7/8)(신규), .region-table td:nth-child(2/3/4/6/7/8)(신규), .region-table th:nth-child(5/9)(신규))

## 2026-08-01
- 지역구분별 가동현황 표 모바일 화면 깨짐(계약개시일/계약종료일/월대여료 텍스트 겹침) 수정
  - 원인: 8/1 신규 추가된 3개 컬럼(계약개시일·계약종료일·월대여료)이 모바일 전용 `table-layout:fixed` 규칙에 폭 미지정 상태로 남아있어, min-width 560px 내에서 남은 여백을 3개 컬럼이 나눠쓰며 텍스트 겹침 발생
  - 수정: 7/8/9번째 컬럼 폭 지정(78px/78px/90px) + white-space:nowrap 추가, 컨테이너 min-width 560px→790px로 확대
  - 변경 영역: CSS(.region-table th:nth-child(7/8/9), .region-table td:nth-child(7/8/9), .table-scroll .region-table)
- 차량별 "주사용자"(운행건수 기준 1~3위) 표기 기능 신규 추가
  - 월별 가동율 표: 차량번호 컬럼 오른쪽(1월 컬럼 왼쪽)에 "주사용자" 컬럼 신규 추가, 순위·이름·건수를 줄바꿈으로 표기(예: `1위 홍길동(12)`), 운행기록 없으면 "–"
  - 공용차량 현황 카드: ① 모델명 아래 표시되던 지역구분(사업자명)이 상단 지역그룹 제목과 중복되어 제거, ② "최근 운행 YYYY-MM-DD" 옆에 최근운행자명 추가 표기, ③ 하단 상태 배지 중 "운행기록없음"/"정상"이 표시되던 케이스를 주사용자(1~3위) 라벨로 대체(단, "점검필요 N건"·"운용중지" 배지는 기존과 동일하게 유지)
  - 집계 기준: 차량별 전체 운행기록(trips)의 운행자(t.user) 필드를 건수 기준 내림차순 정렬(동률 시 이름 가나다순), 개인사용·출퇴근사용 건도 포함하여 집계(가동율 계산과는 별개 지표)
  - 변경 영역: `topDriversForPlate()`(신규), `topDriversCellHtml()`(신규), `topDriversTagHtml()`(신규), `renderMonthly()`, `vcardHtml()`, CSS(`.top-driver-cell`, `.top-drivers-tag`, `.month-table` 컬럼폭 재조정)
- 주사용자 표기 간소화 및 간격 조정
  - 월별 가동율 표·공용차량 현황 카드 모두에서 "N위" 순위 표현과 이름 뒤 운행건수(괄호) 표시를 제거, 이름만 쉼표로 나열(예: `홍길동, 김철수, 이영희`). 정렬 순서는 기존과 동일하게 운행건수 많은 순 유지
  - 공용차량 현황 카드 라벨은 "주사용자 : 이름, 이름, 이름" 형식으로 콜론 추가
  - 월별 가동율 표에서 차량번호 컬럼과 주사용자 컬럼 사이 간격이 과도하게 떨어져 보이던 문제 수정: 차량번호 컬럼 폭 축소(17%→11%, 모바일 130px→90px) 및 우측 패딩 축소(6px→2px), 주사용자 컬럼 폭 확대(13%→19%, 모바일 90px→130px)로 균형 조정. 데스크탑/모바일 미디어쿼리 모두 반영
  - 변경 영역: `topDriversCellHtml()`, `topDriversTagHtml()`, CSS(`.month-table th:first-child`, `.month-table th:nth-child(2)`, `.month-table td:first-child`, 모바일 미디어쿼리 동일 항목)
- 공용차량 현황 카드 모델명 표기 위치 변경
  - 기존: 차량번호 아래 별도 줄에 회색 보조텍스트(.region)로 모델명 표시
  - 변경: 차량번호 줄에 병합하여 "차량번호 - 모델명" 형식으로 표기(예: `181호6175 - 그랜저`). 폰트 크기·색상은 기존 차량번호(.plate 클래스, Paperlogy 16px navy) 그대로 유지
  - 변경 영역: `vcardHtml()`
- 공용차량 현황 카드 모델명 축약 미적용 버그 수정
  - 증상: 위 항목에서 병합 표시한 모델명이 "그랜저/소나타/아반떼"가 아니라 원본 계약 모델명 전체(예: `AVANTE CN7 (G)1.6 모던 2WD AT`)가 그대로 노출됨
  - 원인: 월별 가동율 표(`renderMonthly()`)는 이미 `modelShort()`로 축약해 표시하고 있었으나, 공용차량 현황 카드(`vcardHtml()`)는 `v.model` 원본 문자열을 축약 없이 그대로 출력하고 있었음
  - 조치: `vcardHtml()`에서도 동일하게 `modelShort(v.model)`을 거치도록 통일 → 카드에 `181호6175 - 그랜저`처럼 축약 모델명만 표시
  - 변경 영역: `vcardHtml()` (`v.model` → `modelShort(v.model)`)
- 모바일에서 월별 가동율 표 차량번호 셀(차량번호+차종) 잘림 수정
  - 증상: 좁은 화면에서 차종명(예: 그랜저/소나타 등)이 대부분 잘려 한두 글자만 노출
  - 원인: 모바일 미디어쿼리에서 `.plate-cell`이 가로(flex-row)로 차량번호+차종을 배치하는데, 첫 컬럼 폭이 90px로 고정되어 있어 차량번호 텍스트만으로 폭이 거의 소진되고 차종명에 남는 공간이 거의 없었음(overflow:hidden으로 인해 말줄임표 없이 그대로 잘림)
  - 조치: 모바일에서만 `.plate-cell`을 세로(flex-column)로 배치하여 차량번호/차종이 각각 한 줄씩 컬럼 폭 전체를 사용하도록 변경, 각 줄에 `text-overflow:ellipsis` 적용해 실제로 넘칠 경우에도 "..."으로 자연스럽게 표시되도록 개선(데스크탑 레이아웃은 변경 없음)
  - 변경 영역: CSS(모바일 미디어쿼리 `.plate-cell`, `.plate-cell .plate-num`, `.plate-cell .plate-model`)

## 2026-08-02

- 공용차량 현황 카드 운행기록 표(관리자 수정모드 / 열람전용 URL 공통) 레이아웃 조정
  - 시작거리·종료거리·거리(누계) 표시값에 천단위 구분기호(`,`) 미적용 문제 수정 (기존 주유비 컬럼만 `toLocaleString()` 적용되어 있었음)
  - 컬럼 폭 재배분: 운행기간 15%→13%, 구분 15%→11%, 대차번호 6%→13%. 대차번호 내용이 잘려 보이던 문제 및 구분 컬럼(출퇴근 버튼)이 필요 이상으로 넓게 보이던 문제 완화
  - 관리자 수정모드 기간(시작/종료일자) 입력창을 부모 컬럼 전체 폭에 맞춰 늘어나던 방식(`width:100%`)에서 고정 최대폭(88px)으로 축소해 입력창이 과도하게 커 보이던 문제 수정
  - 헤더(제목)와 셀 내용의 정렬 기준 통일: 헤더 전체 가운데정렬, 시작거리·종료거리·거리(누계)·제출자·상태·구분·대차번호는 내용도 가운데정렬(제목 포함 중간맞춤), 주유비는 기존과 같이 내용 우측정렬 유지
  - 변경 영역: CSS(`.trip-table th/td:nth-child` 폭, `.trip-table td.trip-period .adm-date-from/.adm-date-to`, `.trip-table th`, `.trip-table td[data-label="..."]`(신규)), 운행기록 표 렌더링(시작거리/종료거리/거리(누계) `view-val` 표시부)
- 공용차량 현황 카드 운행기록 표 잔여 이슈 보강 (위 항목에서 놓친 부분)
  - 증상 1: 행 높이가 다른 컬럼(운행기간의 시작/종료 2줄, 구분의 체크박스 2개+출퇴근 버튼 2개)보다 짧은 셀들(시작거리·종료거리·제출자 등)이 세로 방향으로 상단에 붙어 보임(중간맞춤 아님)
    - 원인: `.trip-table th,td`에 `vertical-align`이 명시되어 있지 않았음
    - 조치: `.trip-table th,.trip-table td`에 `vertical-align:middle` 명시 적용
  - 증상 2: 관리자 수정모드로 전환해 시작거리·종료거리를 수정하려 할 때, 입력창에는 여전히 콤마 없는 원본 숫자(예: `22286`)만 표시됨 — 바로 위 항목에서 적용한 천단위 구분기호는 조회(view-val) 상태에만 반영되고, 수정모드 입력창(edit-inp)에는 반영되지 않았던 것
    - 조치: 시작거리·종료거리·거리(누계) 입력창의 최초 렌더값에도 `toLocaleString()` 적용, 타이핑 중에도 실시간으로 콤마가 반영되도록 신규 함수 `formatOdoInput()`(기존 `formatFuelInput()`의 자릿수 그룹핑 로직 재사용) 연결, 콤마가 포함된 입력값을 저장/재계산 시 올바르게 숫자로 파싱하도록 `recalcModalDist()`·`saveTripEdits()`에서 콤마 제거 후 `Number()` 변환하도록 보정
  - 변경 영역: CSS(`.trip-table th,td` vertical-align), 시작거리/종료거리/거리(누계) 렌더링(edit-inp value), `recalcModalDist()`, `formatOdoInput()`(신규), `saveTripEdits()`
- 공용차량 현황 카드 운행기록 표 정렬 재신고 재조사 — 실제 원인은 세로가 아니라 가로 정렬이었음
  - 증상: 수정모드에서 운행기간·운행자·행선지·주유비·상태·대차번호 값이 컬럼 가운데로 안 맞고 좌측에 치우쳐 보임
  - 원인: 입력창(`input.edit-inp`)이 `width:100%`로 셀을 꽉 채우고 있어, 부모 `<td>`에 준 `text-align:center`는 "입력창 박스의 위치"에만 영향을 줄 뿐 입력창 "안의 텍스트"는 계속 브라우저 기본값(좌측정렬)로 보였음. 운행기간은 시작/종료 줄(`.trip-date-row`)이 `display:flex`로 좌측정렬되어 있어 블록 전체가 왼쪽으로 붙어 보였음
  - 조치: 운행자·행선지·상태·대차번호 `input.edit-inp`에 `text-align:center`, 주유비 `input.edit-inp`에는 기존 컨벤션대로 `text-align:right` 직접 지정. 운행기간 `.trip-date-row`에 `justify-content:center` 추가
  - 변경 영역: CSS(`.trip-table td[data-label="..."] input.edit-inp`, `.trip-table td.trip-period .trip-date-row`)

## 2026-08-03

- 월별 가동율 및 운행거리 표에 틀고정(제목행 sticky) 적용
  - 표 영역(`.month-table-wrap`)에 세로 스크롤(`max-height:70vh`, `overflow-y:auto`) 부여, 기존 좌우 스크롤(`overflow-x:auto`)은 유지
  - `.month-table thead th`에 `position:sticky;top:0`(+구분선용 `box-shadow`) 적용해 차량 수가 많아 표가 길어져도 스크롤 시 "차량번호/주사용자/1월~12월/연평균" 제목행이 항상 보이도록 함
  - 변경 영역: CSS(`.month-table-wrap`, `.month-table thead th`)

- 차량 상세 모달 "건별 운행거리 추이" 스파크라인 그래프 x축 및 렌더링 버그 수정
  - 증상: 운행건이 실제로는 7/31, 8/3 등 며칠 간격밖에 안 되는데도, 그래프 선이 상단 월별 가동율 바의 4월~9월 구간에 걸쳐 그려지는 것처럼 보임
  - 원인 ①(x축 설계): 기존 로직은 `trips` 배열의 순번(몇 번째 운행건인지)만으로 등간격 배치했고 실제 날짜 간격은 전혀 반영하지 않았음
  - 원인 ②(렌더링): `<svg viewBox="0 0 560 80" width="100%" height="80">`에 `preserveAspectRatio`를 지정하지 않아 기본값(`xMidYMid meet`)이 적용됨. 실제 렌더링 박스(모달 폭 기준 약 800px대 × 80px)가 viewBox 비율(560:80=7:1)보다 훨씬 넓어, 그래프가 중앙 일부 폭에만 축소되어 그려지고 그 여백이 우연히 상단 월별 바의 특정 월과 겹쳐 보였음(실제 날짜와는 무관한 착시)
  - 조치: `openVehicle()`에서 각 운행건의 `isoDate`를 이용해 x좌표를 실제 날짜 간격에 비례하도록 재계산(날짜 정보가 없거나 모든 날짜가 동일해 구간폭이 0이 되는 경우에는 기존 등간격 방식으로 안전하게 대체). `<svg>`에 `preserveAspectRatio="none"` 추가로 항상 컨테이너 전체 폭을 채우도록 수정
  - 변경 영역: `openVehicle()` (x좌표 계산 로직), sparkline-wrap 내 `<svg>` 태그
- 개인사용(주말·공휴일) 체크 시 주행거리 기준 예상 최소 유류비 안내문구를 주유비 미입력 상태에서도 즉시 표시하도록 개선
  - 증상: 기존 `checkFuelVsDistance()`는 주유비 입력값이 있어야만 최소 유류비를 계산해 경고를 표시했음. 그 결과 개인사용 체크 직후에는 아무 안내도 보이지 않고, 사용자가 주유비 숫자를 입력한 뒤에야 비로소 안내(혹은 경고)가 나타나는 구조였음
  - 조치: 개인사용 체크박스 안내 영역(`personal-notice`) 안에 신규 안내 영역(`fuelminguide-${id}`)을 추가. `checkFuelVsDistance()`에서 주유비 입력 여부와 무관하게 개인사용 체크 + 주행거리(시작/종료거리) 확정 시점에 "현재 주행거리 OOkm 기준 예상 최소 유류비는 약 OOO원" 안내를 우선 표시하도록 분리. 실제 주유비를 입력한 뒤 그 금액이 최소 유류비에 못 미치는 경우의 기존 경고(`fuelwarn`)는 그대로 유지되어, 체크 시점의 사전 안내 → 입력 후 과소입력 경고로 자연스럽게 이어짐
  - 변경 영역: HTML(개인사용 체크박스 안내 템플릿, `fuelminguide-${id}` 신규), `checkFuelVsDistance()`
- 공용차량 현황 카드 운행기록 표(뷰모드): 이전에 입력창(edit-inp)에만 적용됐던 가운데정렬이 조회 상태(view-val, 수정모드 진입 전)의 운행자·행선지 셀에는 반영되지 않아 여전히 좌측정렬로 보이던 문제 수정 | 변경: CSS(`.trip-table td[data-label="운행자"]`, `.trip-table td[data-label="행선지"]`에 `text-align:center` 추가)
- 운행기간 표기 버그 수정 및 형식 통일
  - 증상: 월이 바뀌는 운행기간(예: 7/31~8/3)이 종료일의 "일"만 이어붙여져 `7/31~3`으로 잘못 표기됨
  - 원인: `doSubmit()`/`saveTripEdits()`/`saveUserEdits()` 3곳에 동일한 버그 로직(종료월 없이 종료일만 문자열에 이어붙임)이 중복 존재
  - 조치: 표기 형식을 `YY-MM-DD`(시작=종료 시) / `YY-MM-DD~YY-MM-DD`(기간)로 통일한 공용 함수 `formatTripDateDisplay(fromISO,toISO)`를 신설하고, 위 3개 함수의 중복 로직을 모두 이 함수 호출로 교체. 운행기록 표 렌더링도 저장된 `t.date` 문자열 그대로 쓰지 않고 `isoDate`/`dateTo`로 즉시 재계산해서 표시하도록 변경 — 과거에 이미 잘못 저장된 기존 데이터도 별도 마이그레이션 없이 화면에서 정상 표기됨. 차량카드 상단 "최근 운행"(`vehicleStatsOf()`의 `lastDate`)도 동일 원인의 버그가 있어 함께 수정
  - 변경 영역: `formatTripDateDisplay()`(신규), `doSubmit()`, `saveTripEdits()`, `saveUserEdits()`, `vehicleStatsOf()`, 운행기록 표 렌더링(트립기간 `view-val`)
- 공휴일 자동 갱신 데이터 소스 이중화(공공데이터포털 특일정보 우선 + Nager.Date 폴백)
  - 배경: 기존 `update-kr-holidays.yml`은 공공데이터포털 API키 발급 절차 없이 쓸 수 있는 Nager.Date만 사용 중이었음. 공공데이터포털 API키를 발급받아 정식 공공 데이터 소스로 전환 요청
  - 방식(사용자 선택): 완전 대체가 아닌 **이중화** — 한국천문연구원_특일정보 `getRestDeInfo`(관공서 공휴일, 대체·임시공휴일 반영)를 주 소스로 사용하고, 서비스키 미설정·API 인증오류·네트워크 오류·응답 0건 등 실패 상황에서는 자동으로 기존 Nager.Date 조회로 폴백
  - 연도(당해년+익년) × 월(1~12) 단위로 순회 조회 후 병합, `isHoliday=="Y"` 항목만 필터링해 기존과 동일한 `{"YYYY-MM-DD":"공휴일명"}` 포맷으로 Firebase(`kr-holidays-remote`)에 기록 — index.html 소비 로직(`loadRemoteHolidays()`, `isHoliday()`, `holidayName()` 등)은 변경 없음
  - **운영 반영 필요 조치**: GitHub 저장소 Secret에 `DATA_GO_KR_API_KEY`(공공데이터포털에서 발급받은 서비스키, Decoding 값) 등록 필요. 미등록 시에도 자동으로 Nager.Date 폴백되어 기능 자체는 계속 정상 동작함
  - 변경 영역: `.github/workflows/update-kr-holidays.yml`(전면 재작성), `index.html` 주석(`KR_HOLIDAYS`, `KR_HOLIDAYS_REMOTE` 상단, 코드 로직 변경 없음)
- 차량 상세 모달 "건별 운행거리 추이" 스파크라인에 Y축 정보 추가
  - 증상: 그래프 선만 그려지고 축/눈금/단위가 전혀 없어, 27~30km 같은 소량 데이터든 큰 값이든 선의 높낮이가 무엇을 의미하는지 알 수 없었음
  - 조치: 신규 함수 `sparklineNiceStep()`으로 해당 차량의 실제 건별 거리 최댓값을 기준으로 1/2/5×10^n 단위의 "보기 좋은" 눈금 간격을 자동 산출(약 4개 안팎 눈금), 고정 상한(예: 전 차량 공통 0~4,000km) 없이 차량별 실제 데이터 범위에 맞춰 동적 스케일링. 좌측에 km 눈금선+텍스트 라벨 표시, 각 운행 데이터 포인트에 점(dot) 표시, 운행기록이 없는 차량은 그래프 대신 "운행 기록 없음" 문구로 대체
  - 참고: 운행정보가 없는 구간(월)은 애초에 이 그래프의 좌표 계산 대상이 아니므로(실제 trips 배열 기준으로만 점을 찍음) 별도 처리 불필요했음 — 축 정보 부재만이 실제 원인
  - 변경 영역: `sparklineNiceStep()`(신규), `openVehicle()`(Y축 스케일/그리드/점 계산, svg 마크업)
- "월별 가동율" 표에 운행거리(km) 병기 및 차량별 비교 차트 신설
  - 제목 변경: "월별 가동율" → "월별 가동율 및 운행거리"
  - 표 각 월 셀에 기존 가동율(%) 아래 해당 월 운행거리(km)를 함께 표시(연평균 열에는 연간 총 운행거리 병기) | 변경: `monthCellHtml()`, `renderMonthly()`
  - 표 하단에 "차량별 가동율·운행거리 비교 차트" 섹션 신설(기본 접힘, 펼쳐야 확인 가능). 지역구분별로 그룹핑해 차량마다 연평균 가동율(%) 막대와 연간 총 운행거리(km) 막대를 나란히 표시. 운행거리 막대는 (상세 모달 스파크라인의 차량별 동적 스케일과 달리) 차량 간 비교가 목적이므로 전체 차량 공통 최댓값 기준으로 스케일링 | 변경: `renderMonthlyCompareChart()`(신규), HTML(`#monthlyCompareChartWrap`, `#monthlyCompareChart` 신규 섹션), CSS(`.month-cell-km`, `.mcc-*`)

- [2026-08-03] 차량별 월별 가동율·운행거리 비교 차트를 X축=1~12월 고정 라인차트로 전면 개편
  - 기존: 차량마다 "가동율(연평균%) vs 운행거리(연간합계km)" 두 막대를 나란히 비교 → 요청 취지는 월별 비교(X축=월)였음
  - 변경: 상단에 가동율(%)/운행거리(km) 전환 탭 버튼 추가, 지역본부별 그룹핑된 차량마다 1~12월 추이선(라인차트)+범례 표시
  - 가동율 축은 0~100% 고정, 운행거리 축은 전체 차량의 "월별" 최댓값 기준(연간 합계 아님)으로 스케일링해 지역본부 간에도 비교 가능
  - 변경: `renderMonthlyCompareChart()`(라인차트로 재작성), `setMccMetric()`(신규), `mccMetric`/`MCC_LINE_COLORS`(신규), HTML(`#monthlyCompareChartWrap` 상단 탭 버튼), CSS(`.mcc-chart-block`/`.mcc-svg-wrap`/`.mcc-legend*`/`.mcc-metric-btn` 신규, 미사용 `.mcc-row`/`.mcc-label`/`.mcc-bars`/`.mcc-bar-line`/`.mcc-bar-tag`/`.mcc-bar`/`.mcc-km-val` 제거)

- [2026-08-03] 차량 상세 모달 "건별 운행거리 추이" 스파크라인 x축을 달력(월별) 기준으로 재변경
  - 기존: 실제 운행일자의 최소~최대 범위에만 비례 배치되어, 데이터가 7·8월 두 건뿐이어도 그래프 전체 폭에 걸쳐 그려져 위쪽 "월별 가동율" 표와 달 위치가 대응되지 않는 것처럼 보임
  - 변경: 위쪽 표와 동일한 `monthlyYear`(선택 연도) 1/1~12/31 전체를 x축으로 고정, 해당 연도의 운행 건만 표시. 데이터 없는 달(1~6월)은 빈 공간, 실제 운행일이 있는 달(7월·8월)에만 정확한 위치에 점 표시. 월 구분 점선+1~12월 라벨 하단 추가
  - 변경: `openVehicle()`(sparkYear/yearTrips 기준 x좌표 재계산, sparkMonthGridSvg 신규, 안내문구에 연도 표기)

- [2026-08-03] "차량별 월별 가동율·운행거리 비교차트" 섹션명을 "월별 차량 가동율·운행거리 비교차트"로 변경
  - 변경: HTML(`#monthlyCompareChartWrap` 상단 `<h2>` 텍스트)

- [2026-08-03] "건별 운행거리 추이" 스파크라인에서 일부 운행 건이 실제 발생 월이 아닌 좌측 끝(1월 위치)에 찍히는 문제 수정
  - 원인: isoDate 필드가 비어있는 예외 데이터가 연도 필터링(yearTrips) 단계에서부터 아예 제외되거나, 제외되지 않더라도 위치 계산 단계에서 날짜를 알 수 없어 균등분산 fallback(첫 건은 좌측 끝=1월 위치)으로 배치되던 구조적 문제
  - 수정: 실효 날짜 계산 함수 `resolveTripIsoForSpark()`를 신규 도입해, isoDate가 비어있어도 원본 날짜 텍스트(`t.date`)를 `parseTripDateField()`로 재파싱한 값을 연도 필터링과 좌표 계산 모두에 동일하게 사용하도록 변경(기존에는 이 복구 로직이 좌표 계산 단계에만 있어 필터링 단계에서 이미 누락된 건은 복구되지 못했음)
  - 부가 개선: 월 구분 라벨(1~12월) 가독성 향상(색상 var(--muted)→var(--ink), 크기 8→9px), 비교차트 쪽 월 라벨도 동일하게 개선하고 양끝(1월/12월) 라벨이 잘리지 않도록 정렬 보정(anchor: start/middle/end)
  - 변경: `openVehicle()`(resolveTripIsoForSpark 신규, yearTrips/xs 계산 로직), `renderMonthlyCompareChart()`(monthGridSvg 라벨 스타일/정렬)

- [2026-08-03] "월별 차량 가동율·운행거리 비교차트"를 "사업장별 차량 가동율 운행거리 비교차트"로 개편
  - 기존: 15개 사업장별로 하위 차트를 분리하고, 각 하위 차트 안에서 소속 차량마다 개별 추이선을 그리는 방식(차량 단위 비교)이었음
  - 변경: 사업장별 하위 차트 분리를 없애고 하나의 차트에 15개 사업장을 각각 한 선으로 표시. 각 사업장 선의 월별 값은 해당 사업장 소속 차량들의 평균(평균 가동율%, 평균 운행거리km, 당월 beforeService 아닌 차량만 반영)
  - 운행거리 축도 차량 개별 최댓값이 아닌 사업장 평균값 기준 전체 공통 최댓값으로 스케일링
  - 범례는 차량번호 대신 사업장명으로 표시(클릭 시 기존과 동일하게 하단 공용차량 현황의 해당 사업장 그룹으로 스크롤)
  - 변경: `renderMonthlyCompareChart()`(사업장 평균 집계 로직 추가, 단일 차트로 재작성), `MCC_LINE_COLORS`(15개 사업장 대응 위해 10→15색 확장), HTML(섹션 `<h2>` 제목, 안내문구)

- [2026-08-03] 지역별 열람전용 링크(`?view=readonly&r=토큰`)에서 "사업장별 차량 가동율 운행거리 비교차트" 섹션 숨김 처리
  - 사유: 해당 차트는 15개 사업장 전체를 한 화면에서 비교하는 성격이라 단일 지역 스코프로 제한된 열람모드 취지에 맞지 않음
  - 전체 열람 링크(`?view=readonly`, 토큰 없음)에서는 기존과 동일하게 계속 노출됨
  - 변경: HTML(`.section-head`에 `id="mccSectionHead"` 추가), `applyViewerModeUI()`(viewerRegionToken 존재 시 `#mccSectionHead`·`#monthlyCompareChartWrap` display:none 처리)

- [2026-08-03] "사업장별 차량 가동율 운행거리 비교차트"가 데스크탑 화면에서 가로로 눌려 찌그러져 보이던 버그 수정
  - 원인: `<svg width="100%" height="${h}">`(h는 고정 280px)에 `preserveAspectRatio="none"`까지 겹쳐서, 실제 표시폭(컨테이너 100%, 데스크탑에서 640px보다 훨씬 넓음)과 viewBox(640x280) 비율이 달라도 그 차이를 그대로 강제로 늘려 채웠기 때문
  - 수정: viewBox를 실제 렌더링될 컨테이너 폭에 맞춰 동적으로 계산(기존 비율 640:280 유지)하도록 변경하고 `preserveAspectRatio="none"`을 제거해 항상 1:1로 그려지도록 함
  - 보완: 비교차트 섹션이 접힘 상태(폭 0)로 최초 렌더링되는 구조라, `toggleSection()`에서 이 섹션이 펼쳐질 때 폭을 재측정해 다시 그리도록 추가. 창 크기 변경 시에도 재측정하도록 디바운스 리사이즈 핸들러 신규 추가
  - 함께 요청된 폰트 확대 반영: 안내문구 11px→13px, 범례 11px→13px(스와치 10px→12px), 월별 가동율 표 "주사용자" 컬럼 10px→11.5px(모바일 9px→10.5px)
  - 변경: `renderMonthlyCompareChart()`(컨테이너 폭 측정 로직, svg 태그), `toggleSection()`(펼침 시 재렌더 추가), `initMccChartResize()`(신규), CSS(`.mcc-caption` 신규, `.mcc-legend`/`.mcc-legend-item`/`.mcc-legend-swatch`, `.top-driver-cell`)

- [2026-08-03] 상단 통계 카드(statStrip)에 "총대여료 합계" 카드 신규 추가
  - 위치: 누적 주유비 카드 바로 옆(오른쪽)에 배치
  - 집계 기준: 현재 화면에 노출된 차량(`plates`) 기준 `v.fee`(월대여료) 합계
  - 지역 스코프: 별도 지역 필터링 로직을 추가하지 않아도, 지역본부별 열람전용 링크(`?view=readonly&r=토큰`)는 `applyRegionViewerFilter()`가 이미 `data.vehicles` 자체를 해당 지역 소속 차량으로 제한해두므로 자동으로 해당 사업장 기준 합계만 표시됨
  - 변경: `renderStats()`(`totalFee` 집계 및 카드 마크업 추가), CSS(`.stat-strip` `grid-template-columns` 4열→5열 확장: `1.4fr 1fr 1fr 1fr` → `1.4fr 1fr 1fr 1fr 1fr`)
