# DunningUI Season 4 v4.3.0
Structural Optimization & Combat Stability Edition · Core 5.5 · 2026-12-31  
아즈샤라 호드 더닝 · Dunning, Azshara Horde

## 한국어
블리자드 기본 UI를 유지하면서 HUD, 지도 좌표, 창 이동, 상점 자동화, 개인 프로필을 선택해 사용할 수 있습니다. 미니맵 아이콘 또는 `/dmin`으로 시작하세요.

- Core 5.5는 API 경로와 담당 모듈 목록을 빌드할 때 정리합니다. 실행 중 API 가용성을 확인하고 일시적인 RAM 계측 실패는 다음 측정 주기에 재시도합니다.
- `/dmin export`로 일부 모듈만 로드한 상태에서도 사용량과 공용 UI 객체 수를 확인합니다. HUD를 켜고 비전투 상태에서 65초 뒤 다시 실행하세요. AUTO pending은 현재 모듈 수에 맞는 기준 표본을 기다리는 상태입니다.
- `/dmin bench`는 8개 모듈을 모두 불러옵니다. `/dmin combat`으로 전투 한 번을 기록하고 종료 후 `/dmin combat report`로 결과를 복사합니다. CPU N/A는 측정값이 없다는 뜻입니다.
- 자동 판매와 수리는 편의 기능에서 설정합니다. Shift를 누른 채 상점을 열면 해당 방문에 한해 건너뜁니다.

### 설치 및 복구
와우를 종료하고 WTF와 기존 DunningMinimalT1 계열 8개 폴더를 AddOns 밖에 백업합니다. 설치용 ZIP의 8개 폴더를 World of Warcraft\_retail_\Interface\AddOns 바로 아래에 넣습니다. 폴더 이름을 유지하고 접속 후 `/dmin export`에서 4.3.0과 Core 5.5를 확인합니다. 복구할 때는 게임을 종료하고 백업한 폴더와 필요한 설정을 되돌립니다.

### 검증 범위
RC3에서 버전 표기와 README만 변경했습니다. 대상 빌드는 120107/71586이며 12.2.0은 RC3 모의 시험만 진행했습니다. 단축 회귀 시험 38개, 12개 언어별 메뉴 12경로, 화면 1,000회, 상점 방문 12,000회 모의 시험을 통과했습니다.
12개 언어별 Lua 모의 시험 최대치는 초기 159.6, 전체 512.9, 주요 화면 637.3, 별도 확장 화면 687.4 KiB로 목표를 초과했습니다. RC3 인게임 8개 모듈 877.4 KB는 AUTO pending 상태의 단일 표본입니다. 장시간 상주량과 실전 CPU 사용량은 미확인입니다.

## English
Keep the Blizzard interface and choose your HUD, map coordinates, movable windows, merchant automation and profiles. Open the minimap icon or type `/dmin`.

- Core 5.5 prepares the API inventory at build time, checks availability at runtime and retries failed memory samples on the next interval.
- Use `/dmin export` to inspect loaded packages and pooled widgets. Keep the HUD on and repeat after 65 seconds outside combat. AUTO pending means the current package count has no matching baseline yet.
- `/dmin bench` loads all eight packages. Arm one encounter with `/dmin combat` and copy results with `/dmin combat report` afterward. CPU N/A means no reading was available.
- Enable junk selling and repairs in Utilities. Hold Shift when opening a merchant to skip automation for that visit.

### Install and roll back
Exit WoW. Back up WTF and move the eight existing DunningMinimalT1 folders outside AddOns. Extract the eight folders from the install ZIP directly into World of Warcraft\_retail_\Interface\AddOns. Keep their names. Verify 4.3.0 and Core 5.5 via `/dmin export`. To roll back, exit WoW and restore the previous folders and relevant settings.

### Validation
Only version identifiers and README changed from RC3. Target build 120107/71586. The 12.2.0 checks were simulations on RC3. The shortened 38-suite regression run, 12 menu paths across 12 locales, 1,000 screen opens and 12,000 simulated merchant visits passed.
Mock maxima across locales exceeded the memory targets at 159.6 KiB initially, 512.9 with all modules, 637.3 after main screens and 687.4 in the separate extended scenario. RC3 reported 877.4 KB with eight packages in one live sample before baseline acquisition. Sustained live memory and combat CPU remain unverified.

[GitHub](https://github.com/hosungsss/DunningUI-Season4) · [Issues](https://github.com/hosungsss/DunningUI-Season4/issues)

Install ZIP SHA-256  
`618d42f6464ab43aaa6fb899a9c6bfd78e5c612a70bca9d05e24255c08018b97`
