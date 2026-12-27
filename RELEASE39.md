# DunningUI Season 4 Alpha 3.9 · Community Diagnostics · Core 4.2

**Test build** · [ZIP](dist/DunningUI_Season4_Alpha3_9.zip) · [SHA-256](dist/SHA256SUMS) · 120107 / 120200 PTR candidate

Back up WTF and the previous eight DunningMinimalT1* folders. Move those folders outside AddOns before extracting the installer. Do not install two versions side by side.

| Locale | Installation and voluntary public reporting |
|---|---|
| koKR | 게임 종료 후 8개 폴더를 Interface/AddOns에 풉니다. 미니맵 D 우클릭 → 오류 신고 또는 /dmin bug로 링크를 복사합니다. 계정과 신고가 공개되는 데 동의할 때만 브라우저에서 제출합니다. |
| enUS | Exit WoW and extract eight folders into Interface/AddOns. Use /dmin bug to copy a link. Submit in a browser only if you agree to make your account and report public. |
| frFR | Quittez WoW et extrayez huit dossiers dans Interface/AddOns. Copiez le lien avec /dmin bug. Envoyez seulement si vous acceptez de rendre publics votre compte et le rapport. |
| deDE | WoW beenden und acht Ordner nach Interface/AddOns entpacken. Mit /dmin bug den Link kopieren. Nur absenden, wenn Konto und Meldung öffentlich sein dürfen. |
| esES | Cierra WoW y extrae ocho carpetas en Interface/AddOns. Copia el enlace con /dmin bug. Envía solo si aceptas que la cuenta y el informe sean públicos. |
| itIT | Chiudi WoW ed estrai otto cartelle in Interface/AddOns. Copia il link con /dmin bug. Invia solo se accetti di rendere pubblici account e segnalazione. |
| ptBR | Feche o WoW e extraia oito pastas em Interface/AddOns. Copie o link com /dmin bug. Envie apenas se concordar que a conta e o relato sejam públicos. |
| ruRU | Закройте WoW и распакуйте восемь папок в Interface/AddOns. Скопируйте ссылку через /dmin bug. Отправляйте только при согласии на публикацию профиля и отчёта. |
| zhCN | 退出游戏，将八个文件夹解压到 Interface/AddOns。用 /dmin bug 复制链接。同意公开账号和报告后再提交。 |
| zhTW | 結束遊戲，將八個資料夾解壓縮到 Interface/AddOns。用 /dmin bug 複製連結。同意公開帳號與報告後再提交。 |
| jaJP | WoW を終了し、8 個のフォルダーを Interface/AddOns に展開します。/dmin bug でリンクをコピーし、アカウントと報告の公開に同意する場合のみ送信します。 |
| trTR | WoW’u kapatıp sekiz klasörü Interface/AddOns içine çıkarın. /dmin bug ile bağlantıyı kopyalayın. Yalnızca hesabın ve raporun herkese açık olmasını kabul ediyorsanız gönderin. |

## 신고 처리와 개인정보

게임은 보고서를 전송하지 않는다. Ctrl+C로 링크를 복사하고 브라우저에서 직접 제출한다. 공개 제목과 본문에 같은 코드가 들어간다. 버전, 빌드, 마지막으로 감지한 모듈·오류 종류, 언어만 담는다. 추가 설명은 제출 후 댓글로 작성한다. 채팅이나 전체 로그를 붙이지 않는다. 수동 신고와 빌드 불명 신고는 자동 병합 대상에서 제외한다.

/dmin log는 최근 사건을 최대 12칸에 보관한다. /dmin export는 개인 점검용으로 더 많은 정보를 포함한다. 회복 후에도 마지막 장애를 신고할 수 있다. 전투 중 새 알림은 보류하고 직전과 같은 오류는 연속 알림을 생략한다.

## GitHub triage

Keep the generated title and body unchanged. A valid example is `DUI39-120107-71586-fps-MISSING-koKR`. The fingerprint omits locale. Duplicate means the same build, module and reason. The earliest open issue is the primary. The bot adds labels and maintains its own summary comment. No automatic closures, code changes or API scans. Duplicate counts are open issues, not people. Three reports trigger watch. Counts of 5 and 10 trigger review and high labels. Vendor and blocked actions always request urgent review. Closing or editing a ticket reconciles groups. After a failed job, run DunningUI community reports manually. The workflow needs Actions and read/write access to Issues. Reconciliation reads all issues and comments for classified reports, so very large repositories may hit service limits.


## Alpha 3.9 · 시험판

Core 4.2는 FPS, 지연 시간, 가방 API가 교체되면 전투 밖에서 3회 연속 정상 값을 확인한다. 연속 재연결은 3회로 제한한다. 이후에는 /dmin retry로 수동 재시도한다. 프로필과 설정은 그대로 유지한다. Options 버튼 참조를 한 표로 합쳤고 Game 화면이 닫히면 목록과 필터 참조를 해제한다.

- /dmin bench detail 및 /dmin bench compare는 같은 계측 화면에서 패키지별 메모리와 최초 표본 대비 변화량을 보여 준다. CPU 프로파일링이 꺼져 있으면 N/A로 표시한다.
- /dmin api, /dmin verify, /dmin bug history는 각각 API 보고서, 자가 검사, 최근 사건 기록을 연다.
- 정기 API 검사는 없다. GitHub 분류기는 3.8과 3.9를 분리하여 집계한다. 기존 dui38: 라벨은 호환성을 위해 유지한다. 읽기 요청의 일시 오류만 최대 3회 시도한다.
- [시험 결과](reports/39-tests.txt) · [메모리](reports/39-memory.txt)

The read-only recovery path requires three successful samples after isolation. Three failed rebindings require manual retry. The GitHub bot accepts both DUI38 and DUI39, keeps version groups separate, and retries transient reads only. The 400 KiB release gate remains in effect.

## 운영 검증 · 2026-12-27

공식 저장소의 [#1](https://github.com/hosungsss/DunningUI-Season4/issues/1), [#2](https://github.com/hosungsss/DunningUI-Season4/issues/2)는 합성 빌드 999999-99999999를 이용한 시험이다. 실제 사용자 장애가 아니다. 기존 3.8 형식 확인 후 두 건을 3.9 형식으로 재사용했다. 같은 계정으로 진행해 사용자 수를 검증하지 않았다.

| 실제 GitHub 작업 | 관찰 결과 |
|---|---|
| koKR 및 enUS로 fps-MISSING 등록 | #1 primary, #2 duplicate, 2 issues / 2 locales |
| #1 종료 | #2 primary, 1 issue / 1 locale |
| #2를 Vendor-ERROR로 편집 | Vendor, ERROR, urgent-review로 갱신 |
| 시험 종료 | 두 건 모두 closed |

봇은 종료된 시험 댓글과 라벨을 정리한다. 5건·10건 경계값, 네트워크 오류 및 재시도는 모의 검증이다. 대규모 동시 신고와 게임 내 성능은 아직 미검증이다.

동일한 koKR Lua 5.1 모의 환경, 배포 ZIP별 3회. 초기 HUD 148.295 KiB, 8개 적재 432.801 KiB, 화면 예열 후 549.549 KiB. 100회 반복 후 변화량 −0.438 KiB. 400 KiB 릴리즈 기준을 넘었으며 강제 GC는 오프라인 계측에서만 사용한다. 이전 3.8의 리뷰용 소스와 ZIP은 [기존 커밋](https://github.com/hosungsss/DunningUI-Season4/tree/e6134a60dd37379be7140f62db3e596c7e0852bf)에 남아 있다.
