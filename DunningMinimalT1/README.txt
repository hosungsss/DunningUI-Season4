DunningUI Season 4 4.4.2 Memory Stabilization Edition | 120107 live / 120200 PTR candidate
2027-01-01 | v4.4.2 | Core 6.1 | Dunning (Azshara Horde)
Back up WTF and the eight DunningMinimalT1 folders before updating.
Out of combat use /dmin bench, wait 65s, /dmin export. Repeat export 65s later. Keep HUD on for fallback timers.
AUTO pending means no matching baseline yet. /dmin bench loads all eight packages.
설치 전에 WTF와 기존 8개 폴더를 백업하세요. /dmin 으로 설정을 엽니다.
전투 밖에서 /dmin bench 실행 후 65초와 130초에 /dmin export 결과를 확인하세요. 보조 타이머 사용 시 HUD를 켜세요.
12.2.0 PTR simulation only. Memory targets remain under review.
/dmin github   Ctrl+C, then paste in browser.
/dmin combat   Arm one encounter. /dmin combat off cancels. /dmin combat report copies the result.
/dmin bug  Preview public GitHub report URL and copy with Ctrl+C. Only submit after review.
/dmin bench   RAM by package (loads all eight packages outside combat)
/dmin bench reset   clear baseline only. Use /reload for a cold start.
/dmin caps   Core 6.1 capability report and Vendor Engine 3.3 status.
TARGET = 120107/71586. PATCH = another numeric build of 120107. READ_ONLY disables merchant, CVar and delete-text actions.
READY means required functions were found. Value checks and combat guards still apply.
DB=SESSION preserves schema 4 of DunningMinimalT1DB and disables those writes. Other unsupported schemas stop startup.
API_RESTORED counts recovered capabilities, not successful transactions.

New sales and ordinary repairs stop at 8 s. Until 15 s a money event can complete a pending repair after a confirmed empty junk count, increased funds and unchanged cost.
EMPTY = no initial junk. BAG_CHANGED = skipped. FUNDS = insufficient funds. READ_ONLY = no new requests.
CREDIT_WAIT = pending repair only. API_ERROR = first failed query this visit. Shift while opening skips automation.
Delayed sales recheck available poor-item slot details. Changes or unverifiable bag updates cancel the sale.
GATE=REOPEN이면 상점을 닫고 다시 여세요. 수리에는 개인 소지금만 사용합니다.
DunningUI Season 4 4.4.2 · Language / 언어
미니맵 D 우클릭 → 언어 → 선택 → /reload
Right-click D → Language → choose a language → /reload
/dmin lang    /dmin lang auto    /dmin lang enUS
enUS koKR deDE frFR esES itIT ptBR ruRU zhCN zhTW jaJP trTR
The setting applies across characters. If glyphs are missing, type /dmin lang auto then /reload.
Some diagnostic codes and product names stay in English.
DunningUI Season 4 4.4.2 | Retail 120107/71586
GitHub
https://github.com/hosungsss/DunningUI-Season4
/dmin → 정보 / About → Ctrl+C → Esc
제작자 아즈샤라 호드 더닝 / Dunning (Azshara Horde) | Google 더닝UI
게임 종료 후 WTF와 기존 DunningMinimalT1 계열 폴더를 별도 백업하세요.
기존 TEST 1과 같은 폴더 및 설정을 사용합니다. 백업 후 8개 폴더를 교체하고 다른 더닝UI 버전은 비활성화하세요.
미니맵 D 아이콘 좌클릭 설정 / 우클릭 빠른 메뉴 / Shift+좌클릭 Studio / Ctrl+좌클릭 진단
드래그 이동. 우클릭 메뉴에서 잠금과 숨김 가능. /dmin icon 위치 복원 및 잠금 해제.
기본 UI 모드에서는 /dmin stock 으로 복귀합니다. 안전 모드는 /dmin safe 로 전환합니다.
진단 결과의 RAM과 CPU는 로드된 패키지 합계입니다. CPU는 프로파일링 중에만 표시됩니다.
실제 게임에서 우클릭 메뉴, 위치 저장, 전투 종료 후 복귀, 진단 결과를 확인하세요.
Back up WTF and TEST 1 outside AddOns. Replace all eight folders. Disable other DunningUI versions.
Left click settings, right click shortcuts, Shift+left Studio, Ctrl+left diagnostics.
Drag to move. /dmin icon restores position and visibility. /dmin stock toggles stock mode.
RAM and CPU show loaded package totals. CPU requires profiling. /dmin export opens the report.
Rollback with the game closed by restoring both backups.
개인 프로필 사용법
미니맵 우클릭 → 프로필 → 캐릭터 또는 계정 범위 선택 → 저장된 이름 클릭 → 연결+적용
새 프로필은 이름을 입력한 뒤 새로 저장하세요. 같은 이름을 다시 저장할 수 없습니다.
연결+적용은 현재 전문화에 저장된 설정을 즉시 적용합니다. 기존 연결을 대체합니다.
연결 해제는 현재 전문화의 연결만 지웁니다. 프로필 내용과 현재 화면 설정은 유지합니다.
Profiles: choose scope, select a saved name, then Link + apply to replace the current specialization binding.

2026-12-28 | 4.2.2 | Core 5.0
/dmin vendor  SELL / REPAIR. SENT = requested, CLEAR = no remaining junk or repair cost.
Shift while opening skips this visit. Repairs use personal funds only.
/dmin destroy  Toggle delete text helper (default OFF).
Changing vendor options pauses automation until the next merchant visit.
The delete helper only fills the confirmation text. Check the item before confirming.
상점에서 Shift를 누르면 건너뜁니다. 수리에는 개인 소지금만 사용합니다.
SENT는 요청, CLEAR는 잔여 잡템 수 또는 수리 비용이 0인 상태입니다. 삭제는 직접 확인해야 합니다.

2026-12-27 | 4.0.0 | Season 4 4.0.0
미니맵 실행 메뉴, 전문화 연결 즉시 적용, 로드된 패키지 합산 진단.
Minimap shortcuts, immediate specialization binding, combined metrics for loaded packages.
