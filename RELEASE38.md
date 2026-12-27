# DunningUI Season 4 Alpha 3.8 · Community Diagnostics · Core 4.1

**Test build** · [ZIP](dist/DunningUI_Season4_Alpha3_8.zip) · [SHA-256](dist/SHA256SUMS) · 120107 / 120200 PTR candidate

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

Keep the generated title and body unchanged. A valid example is `DUI38-120107-71586-fps-MISSING-koKR`. The fingerprint omits locale. Duplicate means the same build, module and reason. The earliest open issue is the primary. The bot adds labels and maintains its own summary comment. No automatic closures, code changes or API scans. Duplicate counts are open issues, not people. Counts of 5 and 10 trigger review and high labels. Vendor and blocked actions always request urgent review. Closing or editing a ticket reconciles groups. After a failed job, run DunningUI community reports manually. The workflow needs Actions and read/write access to Issues. Reconciliation reads all issues and comments for classified reports, so very large repositories may hit service limits.

## 검증 범위

동일 환경의 모의 Lua 5.1에서 ZIP별 3회, 10회 예열 후 100회 반복. 이전 3.7과 같은 계측 코드를 사용했다. 전체 적재량은 431.247 → 432.827 KiB로 늘었다. 400 KiB 릴리즈 기준을 충족하지 못해 공개 릴리즈를 보류한다. 실게임, 실제 신고 작성 및 운영 환경의 댓글·라벨 권한 검증은 별도다. GitHub API 정기 검사는 비활성 상태를 유지한다.

- [Verification](reports/38-tests.txt)
- [Memory](reports/38-memory.txt)
