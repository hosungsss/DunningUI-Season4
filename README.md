<p align="center"><img src="Icon.png" width="96" alt="DunningUI"></p>

# DunningUI · Season 4

**Alpha 3.5 · 4.0.0-alpha.3.5** · WoW Retail 한밤 / Midnight · 12.1.7.71586 · Interface 120107

[설치 ZIP 다운로드 / Download ZIP](https://github.com/hosungsss/DunningUI-Season4/raw/refs/heads/main/dist/DunningUI_Season4_Alpha3_5.zip) · [SHA-256](dist/SHA256SUMS) · [변경 이력 / Changelog](CHANGELOG.md) · [Season 3](https://github.com/hosungsss/DunningUI)

**제작자 아즈샤라 호드 더닝 / Dunning, Azshara Horde** · Google 검색어 더닝UI

[3.5 · 12 languages](https://github.com/hosungsss/DunningUI-Season4/releases/tag/v4.0.0-alpha.3.5) · [3.4.1 · Previous version](https://github.com/hosungsss/DunningUI-Season4/releases/tag/v4.0.0-alpha.3.4.1)

## 언어 / Language
미니맵 D 우클릭 → 언어 → 선택 → /reload. 계정 공통입니다. 글자가 깨지면 /dmin lang auto 후 /reload 하세요.
Right-click D → Language → select → /reload. The account-wide setting defaults to the client language. Use /dmin lang enUS then /reload to recover. Fonts depend on your client. Technical status codes remain in English.

enUS koKR deDE frFR esES itIT ptBR ruRU zhCN zhTW jaJP trTR

## GitHub 주소 복사 / Copy repository URL

인게임에서 미니맵 D 아이콘을 좌클릭하고 **정보**를 누르면 주소가 선택됩니다. Ctrl+C로 복사하고 Esc로 닫으세요. 붙여넣기는 Ctrl+V입니다.

Left-click the minimap icon and choose **About**. Press Ctrl+C to copy the selected address, Esc to close and Ctrl+V to paste.

~~~text
https://github.com/hosungsss/DunningUI-Season4
~~~

## 한국어

블리자드 기본 UI에 상태 표시와 편의 기능을 더합니다. 필요한 모듈을 열 때 불러오고, 오류가 발생한 기능을 격리합니다. 

1. 게임을 종료하고 WTF와 기존 DunningMinimalT1 계열 폴더를 AddOns 밖에 백업하세요.
2. 위 설치 ZIP의 8개 폴더를 _retail_/Interface/AddOns/ 바로 아래에 넣으세요. 기존 TEST 1과 같은 폴더와 설정을 사용합니다.
3. 이전 더닝UI를 비활성화하세요. 복구할 때는 게임을 종료하고 백업한 폴더와 WTF를 함께 복원하세요.

미니맵 D 아이콘을 우클릭하고 **프로필**을 선택하세요. 캐릭터 또는 계정 범위를 정한 뒤 저장된 이름을 클릭하고 **연결+적용**을 누르세요. 현재 전문화의 이전 연결을 바꾸고 저장된 설정을 즉시 적용합니다. 새 이름은 먼저 **새로 저장**하세요.

## English

DunningUI adds a compact HUD, layout tools and optional conveniences to the Blizzard interface. It loads packages on demand and isolates failing features. 

Exit WoW and back up WTF and the existing DunningMinimalT1 folders outside AddOns. Replace all eight folders directly under _retail_/Interface/AddOns/ using the installation ZIP above. Disable older DunningUI versions. TEST 1 settings are reused. Restore both backups with WoW closed to roll back.

Right-click the minimap icon, open Profiles, choose Character or Account and select a saved name. **Link + apply** replaces the current specialization binding and applies the selected settings immediately. Save new names first.

## 조작 / Controls

| 입력 / Input | 기능 / Action |
|---|---|
| Left / Right click | 설정 / 빠른 메뉴 · Settings / Shortcuts |
| Shift / Ctrl + left click | UI Studio / 진단 · Diagnostics |
| /dmin icon | 아이콘 위치·표시 복원 / Restore icon |
| /dmin profiles | 개인 프로필 / Profiles |
| /dmin export | 진단 결과 / Diagnostic report |
| /dmin stock | 기본 UI 전환 / Toggle stock UI |

## 폴더 구조 / AddOn folders

| Folder | 역할 / Purpose |
|---|---|
| DunningMinimalT1 | 코어·미니맵 / Core and launcher |
| DunningMinimalT1_Shared | 공용 화면·프로필 / Shared widgets and profiles |
| DunningMinimalT1_Options | 설정·빠른 메뉴 / Settings and shortcuts |
| DunningMinimalT1_Studio | 배치 편집 / Layout editor |
| DunningMinimalT1_Game | 게임 옵션 / Game settings |
| DunningMinimalT1_Utility | 창 이동·상인·지도 / Windows, vendors and maps |
| DunningMinimalT1_Bags | 가방 공간 / Bag space |
| DunningMinimalT1_Diagnostics | 성능·진단 / Metrics and diagnostics |

## 검증 / Verification

Python 3.12 · lupa 2.8

    python -m pip install lupa==2.8
    python -B offline.py verify.py

설치 ZIP은 dist에 있습니다. 검증 시 out에 다시 빌드합니다. 18개 모의 시험을 통과했으며 실게임 검증은 별도입니다.

The installer is in dist. Verification rebuilds it under out and runs 18 offline suites. Live client validation is still required. Check minimap placement, specialization changes and combat transitions in game.
