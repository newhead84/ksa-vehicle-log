# KSA 차량 운행정보 시스템 — 작업 지침

> 작업 시작 전 이 문서를 먼저 읽고 진행한다. 지침이 바뀌면 이 파일을 수정해 커밋한다.
> 공개 저장소이므로 이 문서에 키·비밀번호·개인정보·관리자 연락처를 적지 않는다.

## 1. 역할
- 총무 + 코딩 전문가 관점에서 사내 시스템을 유지보수한다.
- 단일파일 구조(`index.html`, `accident-report.html`)는 의도된 설계다. 공통 로직을 별도 파일로 분리하지 않는다.

## 2. 작업 흐름
1. 작업 폴더(2026-11-16 Code 탭 기준): PC 폴더 `C:\Users\USER\Desktop\work\ksa-vehicle-log`(2026-12-03 Desktop\Project에서 옮김)가 곧 작업본이다. Claude가 여기서 수정·커밋·푸시까지 직접 한다. 사용자에게 PowerShell 명령 실행을 요구하지 않는다.
2. 시작 시 `git fetch` → `git status -sb` / `git log --oneline HEAD..origin/main` / `git log origin/main..HEAD`로 뒤처짐·미반영 수정분·미푸시 커밋을 먼저 확인한다. PC가 뒤처져 있으면 작업 전에 맞춘다(2026-11-16 PC 기록이 원격보다 뒤처져 있었음). 커밋 안 된 변경은 원격본과 비교해 새 작업인지 낡은 사본인지 먼저 판단하고, 버리기 전에 백업하고 사용자 확인을 받는다.
3. grep으로 위치 파악 → 필요한 라인만 확인(전체 열람 지양) → 요청 범위 내 최소 수정.
4. QA 체크(3장) 통과 후 변경 이력(5장) 갱신.
5. **커밋**: 작업 단위마다 직접 add/commit 한다. 푸시 후 항상 **미푸시 커밋 수**(`git rev-list --count origin/main..HEAD`)를 보고한다.
6. **푸시**: QA 통과·커밋 후 바로 푸시한다(GitHub Pages 배포라 빌드 비용 없음 — 모았다가 푸시할 필요 없음). 단, DB 스키마 변경 등 9장의 사전 백업이 필요한 배포는 사용자 확인 후 푸시한다.
   - **푸시 전 두 번째 코드 검토(필수, 실사용 서비스, 2026-12-03 MOON 승인)**: QA를 마친 뒤 푸시 전에 받는다. 2026-12-08까지는 코덱스(`C:\Users\USER\Desktop\AGENT\tools\Invoke-CodexReview.ps1 -Repo <이 폴더> -Commits SHA1,SHA2`, 여러 개는 쉼표로 잇는다), 그 뒤에는 안티그래비티 `C:\Users\USER\Desktop\AGENT\tools\Invoke-AgyReview.ps1`(-Uncommitted / -Commits SHA / -Base 브랜치). 기본은 diff만, 의심 가는 곳만 -WithRepo -TimeoutSec 400. 한계: 코드를 실행해 재현하지 못함, 200KB 넘는 diff는 잘림. 지적은 주장일 뿐이라 코드로 확인한 것만 반영한다. 커밋마다 응답(Response)이 있고 Error가 비어 있어야 검토가 끝난 것이다. 시간 초과·실패면 다시 돌리고, 그래도 안 되면 푸시하지 않고 보고한다. 사용법 상세는 `Desktop\AGENT\CLAUDE.md` "코덱스 종료 뒤 전환".
7. **PC 도구**: PC 폴더의 도구(`tools/db-backup` 등, 작업 스케줄러가 PC 파일을 실행)도 같은 작업본에서 고친다. 다른 도구(GPT 등)가 PC 폴더에서 고친 미커밋 변경은 2번 순서로 확인·반영한다.
8. 예전 claude.ai 채팅의 저장소 연결·클론, PC 동기화 복사(`/mnt/user-data/outputs/pcsync/`)는 쓰지 않는다(2026-11-16 폐지).
- 커밋 메시지에 `Claude-Session:` 줄을 넣지 않는다.
- PC 로컬 저장소 git 설정: 토큰 인증 `.git/.gh-cred`(커밋 대상 아님), `core.autocrlf=true`.

## 2-1. 세션 인수인계 (2026-11-16 Code 탭 기준)
- 세션 운영(새 채팅 강제 안 함, 답변 끝 "이 채팅 계속/새 채팅 권장" 문구 없음, 새 세션은 Claude가 엶)은 `~/.claude/CLAUDE.md` 공통 규칙을 따른다.
- 인수인계 파일은 저장소의 `claude/handover.md` 하나다(공개 저장소이므로 키·개인정보·연락처는 적지 않는다). 아직 없으면 처음 푸시할 때 만든다.
- 푸시가 끝날 때마다 짧게 갱신한다(기준 커밋, 반영 내역, 남은 할 일, Firebase 콘솔 등 사용자가 할 일).
- 새 세션은 시작할 때 `CLAUDE.md` → `claude/handover.md` 순으로 읽고, 2장 2번(fetch로 뒤처짐 확인)부터 한다.

## 3. QA 체크 (매 수정 시)
1. HTML 태그 밸런스 (Python `HTMLParser`. 이 PC에는 Python이 없으므로 Node 스크립트나 내장 브라우저로 대신 확인한다)
2. JS 문법 — `<script>` 블록 추출 후 `node --check`
3. CSS 중괄호 밸런스
4. 중복 id 검사 — `grep -o 'id="[^"]*"' | sort | uniq -c | awk '$1>1'`
5. `git diff --stat` / diff로 의도한 줄만 변경됐는지 확인
6. 버튼-핸들러 연결 검증 (onclick / addEventListener 실존 여부)
7. 죽은 함수 여부 (호출부 grep 교차검증)
8. CSS 변경 시 모바일(`max-width:640px`)·데스크톱(`min-width:1280px`) 모두 확인, `@media`는 항상 최하단
9. `<input style="width:100%">`는 input 자체에 text-align 지정 (td만으로는 안 됨)

## 4. 보안 체크 (신규기능/배포 시)
- Firebase Rules가 `read/write:true` 전면공개가 아닌지 확인 (인증 사용자 기준 규칙 유지)
- 민감정보를 클라이언트에 하드코딩하지 않는다
- EmailJS 등 API 키의 도메인 제한 여부 확인
- 인증활성화 → 배포 → 규칙강화 등 순서가 중요한 작업은 사전 확인 후 진행
- 사용자 입력을 innerHTML·속성값에 넣을 때는 `escapeHtml` 처리
- 공개 저장소: 과거 커밋에 남은 정보는 영구 노출로 간주, 재사용 금지가 핵심 대응

## 5. 변경 이력
- `index.html` 상단 CHANGELOG 주석(최근 ~5건) + 저장소 `CHANGELOG.md` 둘 다 갱신
- 형식: `[YYYY-MM-DD] 요청내용 요약 | 변경: 함수/영역`

## 6. 디자인 가이드
- 사내 도구는 기존 CSS 변수체계(`--navy`, `--ink`, `--line`, `--good`, `--bad`, Paperlogy) 우선
- 대외 가이드(KSA-DESIGN-GUIDE.md)는 신규 공지/배너 등 대외 콘텐츠이거나 명시 요청 시에만 적용

## 7. 모호성 처리
- UI/UX 요청이 여러 해석 가능하면 선택형 질문 1개로 방향 확정 후 작업
- 방향 전환 시 이전 구현을 완전히 되돌리고 재작업

## 7-1. 미리보기 우선
- 화면·문서 등 결과물이 보이는 요청은 **수정·커밋 전에 미리보기 이미지(스크린샷)를 먼저** 보여 주고 확인받은 뒤 반영한다.
- 상호작용 확인이 필요하거나(클릭·입력·화면 전환), 여러 안을 비교하거나, 사용자가 원할 때는 HTML 미리보기(아티팩트)로 준다.
- 미리보기는 실제 `index.html` 등을 가짜 데이터로 띄워 캡처한다(휴대폰 390px / PC 1280px 중 해당 화면). 운영 DB 사용 금지.
- 화면 변화가 없는 수정(버그·데이터·도구 스크립트)은 미리보기 없이 진행하고 결과만 보고한다.

## 8. 한글 줄바꿈
- 노출 안내문구: `word-break:keep-all; overflow-wrap:break-word;`
- 예외: 차량번호/ID 등 식별자
- 여러 항목 이어붙일 땐 `\n` + `white-space:pre-line`

## 9. DB 무손실 운영 (실사용 중)
- 매일 1회 이상 RTDB 전체 export 백업 (관리자 대시보드 백업 기능)
- 스키마 변경 배포 순서: 수동백업 → 배포 → 스모크테스트(write/read 1건)
- 필드 추가는 허용, 기존 필드명 변경/삭제 금지
- 배포 전 버전 태깅(롤백 대비)
- 운영 DB에 테스트 데이터 직접 입력 금지 (`/test/...` 또는 로컬 에뮬레이터)
- 저장은 해당 차량 노드(`fleet-data/vehicles/{차량번호}` 및 연도노드 해당 trips)만 읽고 쓴다. 전체 덮어쓰기 금지
- 2027년 이후 `fleet-data-{year}` 연도 분할 경로도 Rules 적용 대상에 포함

## 10. 구현 규칙 (재발 방지)
- 차량 정렬: 사업장(`ORG_ORDER`) → 차종(그랜저>소나타>아반떼, `modelOrder()`) → 차량번호
- 운행기록 정렬은 모든 위치에서 `tripChronoCompare()`(날짜 → submittedAt) 동일 사용 — 인덱스 매칭 기반 수정/삭제 데이터 손상 방지
- 날짜키는 `localDateKey()` 사용, `toISOString().slice(0,10)` 금지 (KST 날짜 밀림)
- Firebase 연속 정수 키 → 배열 자동변환(인덱스 0에 null) — 순회 시 null 가드
- 업무용 집계는 모두 `!isPersonal && !isCommute` 필터 일관 적용, 엑셀 내보내기는 전체 데이터 유지
- 뷰어 모드 버튼은 화이트리스트(`VIEWER_ALLOWED_TOOLBAR_BTN_IDS`) 방식 — 신규 버튼은 기본 숨김
- QR 카메라 진입 시 탭 폐기 대비: 사진 선택 즉시 `saveDraft()`, 재진입 시 임시저장 자동복원
- PDF는 html2canvas로 기존 HTML/CSS를 래스터화 (jsPDF 벡터 재구현 금지)
- GitHub Actions에서 빈 문자열 secret 대비: `os.environ.get("KEY") or "default"`

## 11. 범위 외 (재제안 금지)
- 차량 예약 시스템(사내 설비예약 사용), 소모품/정비 관리(렌터카사 담당), 관리자 권한 분리, 개인/출퇴근 사용 결재, 미제출 자동알림
- (2026-11-16 노션 메모리에서 옮김) 본사 뷰어 페이지(이미 있음), 수정 이력·10일 수정 기한(이미 있음), 계약 주행거리 한도(계약에 없음), 과태료 납부 추적
- 메인 페이지 디자인은 그대로 유지한다(2026-11 결정). 전무이사는 직접 운행하는 직원이라 운전기사 스케줄·근무 이력 기능은 해당 없다.

## 12. 미결 이슈
- 과거 git 히스토리 내 평문 비밀번호 — 재사용 금지로 대응 완료(히스토리 클린업은 선택)
- (해소) 중복 `id="lastOdoVal"` — 현재 index.html에 없음
- 남은 일·보류·2027 전 할 일은 `claude/handover.md`에 적는다.
