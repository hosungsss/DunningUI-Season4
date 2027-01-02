# DunningUI Season 4 v4.5.2
**Memory Optimization & Stability Edition** · 2027-01-02 · Dunning (Azshara Horde)

## 한국어
블리자드 기본 UI를 유지하면서 필요한 기능을 선택하는 한밤 리테일용 애드온입니다. 미니맵 아이콘 또는 `/dmin`으로 시작하세요.

### 변경 사항
- 코어 내부 참조를 줄이고 정상 설정이 바뀔 때만 복구용 사본을 만듭니다.
- UI Studio 버튼 참조를 통합하고 미니맵 아이콘을 끌 때 같은 각도에서 반복 배치하는 작업을 줄였습니다.
- 전투 계측은 관측된 시간 구간만 기록하며 정상 종료 후 비워 둔 표를 다음 측정에 재사용합니다.
- 12개 언어와 기존 프로필, 네 가지 디자인, 자동 수리 및 잡템 판매 기능을 유지했습니다.

### 설치와 사용
1. 게임을 종료하고 WTF 및 기존 DunningMinimalT1 관련 폴더 8개를 백업하세요.
2. 설치 ZIP 안의 폴더 8개를 World of Warcraft/_retail_/Interface/AddOns 바로 아래에 풀어 주세요. 기존 버전은 백업 후 교체하세요.
3. 캐릭터 선택 화면에서 애드온을 활성화하세요. `/dmin studio`로 배치를 조정하고 `/dmin lang`으로 언어를 선택하세요.
4. 상점 자동화는 편의 기능에서 설정하세요. Shift를 누른 채 상점을 열면 해당 방문에서 자동 판매와 수리를 건너뜁니다.

### 검증 범위
12.1.7 빌드 71586에서 사용자가 공유한 전체 모듈 8/8 측정값은 636.4 KB였습니다. 자동 측정은 대기 중이었고 CPU 값은 제공되지 않았습니다. 이 수치는 장시간 평균이나 상한이 아닙니다. 12.2.0은 모의 검증만 진행했습니다. Lua 모의 기능 시험 38개는 통과했으나 상주 메모리 목표 5개와 기존 CI 메모리 검사는 미달했습니다.

## English
Keep Blizzard’s familiar layout and choose the tools you need. Open the minimap menu or type `/dmin` to get started in WoW Retail.

### Changes
- Reduced internal core references and avoided copying unchanged recovery settings.
- Consolidated Studio button references and skipped redundant minimap positioning while dragging.
- Combat profiling now records only observed frame-time buckets and reuses a cleared table after each completed session.
- Retained all 12 languages, profiles, four styles, automatic repairs and junk sales.

### Installation and use
1. Exit WoW. Back up WTF and all eight existing DunningMinimalT1 folders.
2. Replace the old folders with the eight folders from the install ZIP directly under World of Warcraft/_retail_/Interface/AddOns.
3. Enable the addon at character selection. Use `/dmin studio` for layout and `/dmin lang` for language.
4. Configure vendor automation in the utilities menu. Hold Shift while opening a merchant to skip automatic sales and repairs for that visit.

### Validation
A player report on 12.1.7 build 71586 showed 636.4 KB with all eight modules loaded. Automatic sampling was pending and CPU data was unavailable. This single reading is neither a long-term average nor a cap. Testing for 12.2.0 was simulation only. All 38 functional suites passed in the Lua harness. Five resident memory targets and the existing CI memory gate remain unmet.

[GitHub](https://github.com/hosungsss/DunningUI-Season4) · [Issues](https://github.com/hosungsss/DunningUI-Season4/issues)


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
/dmin caps   Core 7.0 capability report and Vendor Engine 3.3 status.
TARGET = 120107/71586. PATCH = another numeric build of 120107. READ_ONLY disables merchant, CVar and delete-text actions.
READY means required functions were found. Value checks and combat guards still apply.
DB=SESSION preserves schema 4 of DunningMinimalT1DB and disables those writes. Other unsupported schemas stop startup.
API_RESTORED counts recovered capabilities, not successful transactions.

New sales and ordinary repairs stop at 8 s. Until 15 s a money event can complete a pending repair after a confirmed empty junk count, increased funds and unchanged cost.
EMPTY = no initial junk. BAG_CHANGED = skipped. FUNDS = insufficient funds. READ_ONLY = no new requests.
CREDIT_WAIT = pending repair only. API_ERROR = first failed query this visit. Shift while opening skips automation.
Delayed sales recheck available poor-item slot details. Changes or unverifiable bag updates cancel the sale.
GATE=REOPEN이면 상점을 닫고 다시 여세요. 수리에는 개인 소지금만 사용합니다.
DunningUI Season 4 4.5.2 · Language / 언어
미니맵 D 우클릭 → 언어 → 선택 → /reload
Right-click D → Language → choose a language → /reload
/dmin lang    /dmin lang auto    /dmin lang enUS
enUS koKR deDE frFR esES itIT ptBR ruRU zhCN zhTW jaJP trTR
The setting applies across characters. If glyphs are missing, type /dmin lang auto then /reload.
Some diagnostic codes and product names stay in English.
DunningUI Season 4 4.5.2 | Retail 120107/71586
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
