<p align="center"><img src="Icon.png" width="96" height="96" alt="DunningUI"></p>

# DunningUI · Season 4

**v4.5.2 · 정식판 / Stable · Core 7.0 · 12 languages**  
WoW Retail · 한밤 / Midnight · 12.1.7.71586 · Interface 120107

[**설치 ZIP 다운로드 · Download v4.5.2**](https://github.com/hosungsss/DunningUI-Season4/releases/download/v4.5.2/DunningUI-Season4-v4.5.2.zip) · [Release notes](RELEASE452.md) · [Wiki](https://github.com/hosungsss/DunningUI-Season4/wiki) · [SHA-256](dist/SHA256SUMS)
### v4.5.2 · Memory Optimization & Stability Edition

설정이 바뀔 때만 복구용 사본을 만들고 전투 측정이 끝나면 기록 표를 비워 재사용합니다.  
Recovery snapshots now skip unchanged settings. Combat profiling clears and reuses its sample table.

**8/8 · 636.4 KB** — 한밤 12.1.7 단일 측정값입니다. 자동 계측은 대기 중이었으며 CPU는 미측정입니다.  
One player reading on 12.1.7. Automatic sampling was pending and CPU data was unavailable.


**자동 계측 · RAM** — `/dmin bench reset` → `/dmin bench` → 325 s out of combat → `/dmin export` · 8/8 · last5

모의 메모리 목표 미달 · Simulated memory targets missed. [결과 · Results](RELEASE452.md)


블리자드 기본 화면을 유지하면서 HUD와 좌표를 배치하고 전문화별 프로필을 연결하세요.  
Keep the Blizzard interface, customize your HUD and link profiles to specializations.

미니맵 아이콘 · Minimap menu `/dmin` · Studio `/dmin studio` · GitHub `/dmin github`  
전투 전 · Before combat `/dmin combat` → 전투 후 · After combat `/dmin combat report`

[한국어](#ko) · [English](#en) · [Languages](#languages) · [Controls](#controls) · [폴더 · Folders](#modules) · [코어 · Core 7.0](#core) · [Troubleshooting](#help) · [Verification](#verify)

**제작자** 아즈샤라 호드 더닝 · **Author** Dunning, Azshara Horde · [Google에서 더닝UI 검색](https://www.google.com/search?q=더닝UI)

<a id="ko"></a>

## 한국어

### 설치 및 업데이트

1. WoW를 종료하고 `WTF`와 기존 `DunningMinimalT1` 계열 폴더를 `AddOns` 밖에 백업하세요.
2. [설치용 ZIP](dist/DunningUI_Season4_4.5.2.zip)을 풀어 **폴더 8개**를 `World of Warcraft\_retail_\Interface\AddOns\` 바로 아래에 넣으세요. 업데이트할 때는 기존 8개 폴더를 교체하세요.
3. 아래 경로처럼 폴더가 한 번만 중첩되는지 확인하세요. 캐릭터 선택 화면에서 구버전 더닝UI를 끄고 시즌 4를 활성화하세요.

```text
_retail_\Interface\AddOns\DunningMinimalT1\DunningMinimalT1.toc
```

### 첫 설정

- **미니맵 D 아이콘**을 좌클릭하면 설정, 우클릭하면 빠른 메뉴가 열립니다. 아이콘을 드래그해 위치를 바꿀 수 있습니다.
- **언어**는 기본적으로 클라이언트 설정을 따릅니다. D 우클릭 → **언어** → 원하는 언어 선택 후 채팅창에 `/reload`를 입력하세요. 같은 계정의 다른 캐릭터에도 적용됩니다.
- **전문화별 프로필**은 D 우클릭 → **프로필**에서 캐릭터 또는 계정 범위를 고른 뒤 이름을 입력하고 **새로 저장**하세요. 목록에서 이름을 선택하고 **연결+적용**을 누르면 현재 전문화의 이전 연결을 교체하고 즉시 적용합니다.
- **창 이동**을 켜면 지원하는 창 상단에 금색 손잡이가 나타납니다. 비전투 중 왼쪽 버튼으로 끌고, 우클릭하면 원래 위치로 돌아갑니다. 보호된 창은 이동이 제한됩니다.
- **자동 판매와 수리**는 별도로 켜야 합니다. 자동 수리에는 개인 골드가 사용됩니다. 상인을 열 때 Shift를 누르면 두 기능을 건너뜁니다.

<a id="en"></a>

## English

### Install or update

1. Exit WoW. Back up `WTF` and any existing `DunningMinimalT1` folders outside `AddOns`.
2. Extract the [installer ZIP](dist/DunningUI_Season4_4.5.2.zip) directly into `World of Warcraft/_retail_/Interface/AddOns/`. Replace all **eight folders** when updating. The GitHub source archives are for developers.
3. Check for `AddOns/DunningMinimalT1/DunningMinimalT1.toc`. Disable earlier DunningUI versions and enable Season 4 at character selection.

### First session

- **Minimap D** opens settings on left-click and shortcuts on right-click. Drag to reposition it.
- **Language** follows the client by default. Right-click D → **Language**, choose a language and type `/reload`. The selection applies across the account.
- **Profiles** lets you save settings for a character or account. Right-click D → **Profiles**, choose a scope, enter a name and select **Save new**. Select the saved name and click **Link + apply** to replace the current specialization binding and apply it immediately.
- **Move windows** adds a gold handle to supported windows. Drag it out of combat or right-click it to reset the position. Protected frames may be unavailable.
- **Selling junk and repairing gear** are opt-in. Repairs spend your own gold. Hold Shift when opening a vendor to skip both actions.

<a id="languages"></a>

## 언어별 공식 Wiki · Language guides

언어 이름을 클릭하면 해당 언어의 공식 사용 안내서가 열립니다.
Select a language name to open its official Wiki guide.

[12개 언어별 변경 사항과 설치 방법 · Localized release notes and installation](RELEASE41.md)

각 명령어 입력 후 `/reload`를 실행하세요. · Run `/reload` after the command.

| 언어 · Language | 명령어 · Command | 언어 · Language | 명령어 · Command |
|---|---|---|---|
| [한국어](https://github.com/hosungsss/DunningUI-Season4/wiki/Guide%E2%80%90koKR) | `/dmin lang koKR` | [English](https://github.com/hosungsss/DunningUI-Season4/wiki/Guide%E2%80%90enUS) | `/dmin lang enUS` |
| [Deutsch](https://github.com/hosungsss/DunningUI-Season4/wiki/Guide%E2%80%90deDE) | `/dmin lang deDE` | [Français](https://github.com/hosungsss/DunningUI-Season4/wiki/Guide%E2%80%90frFR) | `/dmin lang frFR` |
| [Español](https://github.com/hosungsss/DunningUI-Season4/wiki/Guide%E2%80%90esES) | `/dmin lang esES` | [Italiano](https://github.com/hosungsss/DunningUI-Season4/wiki/Guide%E2%80%90itIT) | `/dmin lang itIT` |
| [Português brasileiro](https://github.com/hosungsss/DunningUI-Season4/wiki/Guide%E2%80%90ptBR) | `/dmin lang ptBR` | [Русский](https://github.com/hosungsss/DunningUI-Season4/wiki/Guide%E2%80%90ruRU) | `/dmin lang ruRU` |
| [简体中文](https://github.com/hosungsss/DunningUI-Season4/wiki/Guide%E2%80%90zhCN) | `/dmin lang zhCN` | [繁體中文](https://github.com/hosungsss/DunningUI-Season4/wiki/Guide%E2%80%90zhTW) | `/dmin lang zhTW` |
| [日本語](https://github.com/hosungsss/DunningUI-Season4/wiki/Guide%E2%80%90jaJP) | `/dmin lang jaJP` | [Türkçe](https://github.com/hosungsss/DunningUI-Season4/wiki/Guide%E2%80%90trTR) | `/dmin lang trTR` |

`enGB` → `enUS` · `esMX` → `esES`

일부 진단 코드와 제품명은 영어로 표시됩니다. 글꼴 지원은 게임 클라이언트에 따라 다릅니다.
Some diagnostic codes and product names remain in English. Font coverage depends on the game client.

<a id="controls"></a>

## 빠른 조작 · Controls

| 미니맵 D · Minimap D | 명령어 · Command | 기능 · Action |
|---|---|---|
| 좌클릭 · Left-click | `/dmin` | 설정 · Settings |
| 우클릭 · Right-click | — | 빠른 메뉴 · Shortcuts |
| Shift + 좌클릭 · Shift + Left-click | `/dmin studio` | HUD·미니맵·세계 지도 배치 · HUD and map layout |
| Ctrl + 좌클릭 · Ctrl + Left-click | `/dmin diag` | 성능 및 진단 · Performance and diagnostics |
| — | `/dmin game` | 게임 설정 · Game settings |
| — | `/dmin profiles` | 프로필 · Profiles |
| — | `/dmin lang` | 언어 선택 · Language picker |
| — | `/dmin test` | 클라이언트 점검 · Client check |
| — | `/dmin export` | 진단 결과 복사 · Export diagnostics |
| — | `/dmin bench` | 8개 패키지 메모리 측정 · Load and measure all eight packages |
| — | `/dmin combat` | 다음 전투 기록 예약 · Arm one encounter |
| — | `/dmin combat report` | 전투 결과 복사 · Copy the encounter report |
| — | `/dmin combat off` | 기록 취소 · Cancel capture |
| — | `/dmin github` | 저장소 주소 복사 · Copy the repository URL |

**GitHub 주소 복사 · Copy the GitHub URL**
D 좌클릭 → 정보 → Ctrl+C → Esc · Left-click D → About → Ctrl+C → Esc

```text
https://github.com/hosungsss/DunningUI-Season4
```

<a id="modules"></a>

## 폴더 구조 · Folder layout

**설치할 때** `_retail_/Interface/AddOns/` 바로 아래에 다음 8개 폴더를 나란히 두세요. 첫 번째 폴더는 기본 코어이고 나머지 7개는 기능을 사용할 때 불러옵니다. 폴더 이름은 시즌 4에서도 `DunningMinimalT1`으로 시작합니다.

**Installation** Place all eight folders side by side under `_retail_/Interface/AddOns/`. The base package loads at startup. The other seven load on demand. Keep the folder names unchanged.

| 폴더 · Folder | 역할 · Purpose | 소스 순서 · Source TOC | 배포 ZIP · Packed Lua |
|---|---|---|---|
| [DunningMinimalT1/](DunningMinimalT1/) | 코어·HUD·미니맵 버튼 · Core, HUD and launcher | [17 Lua](DunningMinimalT1/DunningMinimalT1.toc) | `Loader.lua` |
| [DunningMinimalT1_Shared/](DunningMinimalT1_Shared/) | 공용 화면·프로필 · Shared widgets and profiles | [3 Lua](DunningMinimalT1_Shared/DunningMinimalT1_Shared.toc) | `Layout.lua` |
| [DunningMinimalT1_Options/](DunningMinimalT1_Options/) | 설정·빠른 메뉴·언어 · Settings, shortcuts and languages | [6 Lua](DunningMinimalT1_Options/DunningMinimalT1_Options.toc) | `Locales.lua` |
| [DunningMinimalT1_Studio/](DunningMinimalT1_Studio/) | HUD·좌표 배치 · HUD and coordinate layout | [1 Lua](DunningMinimalT1_Studio/DunningMinimalT1_Studio.toc) | `Studio.lua` |
| [DunningMinimalT1_Game/](DunningMinimalT1_Game/) | 게임 설정·프리셋 · Game settings and presets | [2 Lua](DunningMinimalT1_Game/DunningMinimalT1_Game.toc) | `Game.lua` |
| [DunningMinimalT1_Utility/](DunningMinimalT1_Utility/) | 창 이동·상인·지도·채팅 · Windows, vendors, maps and chat | [5 Lua](DunningMinimalT1_Utility/DunningMinimalT1_Utility.toc) | `Windows.lua` |
| [DunningMinimalT1_Bags/](DunningMinimalT1_Bags/) | 가방 여유 공간 · Free bag slots | [1 Lua](DunningMinimalT1_Bags/DunningMinimalT1_Bags.toc) | `Bags.lua` |
| [DunningMinimalT1_Diagnostics/](DunningMinimalT1_Diagnostics/) | 메모리·전투 기록 · Memory and encounter reports | [3 Lua](DunningMinimalT1_Diagnostics/DunningMinimalT1_Diagnostics.toc) | `Metrics.lua` |

**소스와 ZIP의 차이** [maintain.py](maintain.py)는 각 `.toc` 순서대로 Lua 소스를 묶습니다. 예를 들어 배포본의 `Windows.lua`에는 상인·지도·채팅 기능도 포함됩니다. 수정할 때는 왼쪽 폴더의 원본 파일을 사용하세요.

**Source and ZIP** The packager combines each folder’s Lua files in TOC order. The installer contains one Lua file per package. Follow the source TOC links above when editing individual modules.

| 저장소 경로 · Repository path | 용도 · Purpose |
|---|---|
| [dist/](dist/) | 버전별 설치 ZIP과 SHA-256 · Versioned installers and checksums |
| [registry/](registry/) | API 기준 자료와 모듈 의존성 · API snapshots and module dependencies |
| [reports/](reports/) | [v4.5.2 검증 결과 · Verification results](reports/validated452.txt) |
| [.github/workflows/](.github/workflows/) | 검증·배포 자동화 · Verification and release workflows |

<a id="core"></a>

**Core 7.0** · `Capabilities.lua` → `/dmin caps` · **Vendor Engine 4.0** · `Vendor.lua` → `/dmin vendor`

## 코어 구조 · Core 7.0 architecture

**v4.5.2**는 애드온 배포 버전이고 **7.0**은 내부 코어 버전입니다. 아래 화살표는 실행 흐름과 의존 관계를 나타냅니다. 파일 로딩 순서는 [코어 TOC](DunningMinimalT1/DunningMinimalT1.toc)에서 확인할 수 있습니다.

**v4.5.2** is the addon release. **7.0** identifies its runtime core. The diagram shows runtime paths. The core TOC lists the exact file order.

```mermaid
flowchart TD
    A["PLAYER_LOGIN"] --> B["API.lua · 보호 조건 / Guards"]
    B --> C["Core.lua · 설정 및 이벤트 / Settings and events"]
    C --> D["Runtime.lua · 공유 타이머 / Shared ticker"]
    D --> E["Display.lua · HUD"]
    E --> F["Recovery.lua · 측정값 검증 / Metric checks"]
    C --> G["Loader.lua · 요청 시 로드 / On demand"]
    G --> H["Shared → Options, Studio, Game, Diagnostics"]
    G --> I["Utility, Bags"]
```

| 동작 · Stage | 담당 소스 · Implementation |
|---|---|
| 시작 · Startup | [Core](DunningMinimalT1/Core.lua)와 [API](DunningMinimalT1/API.lua)가 전투·제한값 보호 함수를 확인하고 [History](DunningMinimalT1/History.lua)에서 설정을 복원합니다. · Core checks combat and secret-value guards before restoring settings. |
| 기능 로드 · Loading | [Loader](DunningMinimalT1/Loader.lua)는 전투 중 새 패키지 로드를 거부합니다. 준비 확인 후 등록 내용을 적용합니다. · The loader checks readiness before committing staged registrations outside combat. |
| 화면 갱신 · Updates | [Runtime](DunningMinimalT1/Runtime.lua)은 HUD와 좌표에 3초 타이머를 공유합니다. 전투 중에는 HUD 처리 뒤 해당 주기를 종료합니다. · HUD and coordinates share a three-second ticker. In combat the tick ends after HUD work. |
| 부하 조절 · Load control | [Optimize](DunningMinimalT1/Optimize.lua)는 자동 모드에서 부하 신호가 두 번 연속 나타나면 LIGHT로 전환하고 정상 표본 세 번 후 복귀합니다. · Two consecutive poor samples trigger LIGHT. Three healthy samples clear it. |
| 오류 복구 · Recovery | [Recovery](DunningMinimalT1/Recovery.lua)는 FPS·지연 시간 API 변경을 확인합니다. Runtime은 HUD와 좌표 모듈의 재시도를 3초, 9초, 30초로 제한합니다. · Metric checks and module retries are separate. Only read-only displays are retried. Vendor actions are never replayed. |
| 격리 · Isolation | [Resilience](DunningMinimalT1/Resilience.lua)는 반복 실패한 기능을 격리합니다. 두 표시 모듈 모두 격리되면 전투 밖에서 안전 모드로 전환합니다. · When both displays are isolated, safe mode takes effect outside combat. |

**진단 해석 · Reading diagnostics**

- `RAM (6/8)`은 현재 적재된 여섯 패키지의 합계입니다. `/dmin bench`는 나머지도 불러오므로 초기 상태를 비교하려면 먼저 `/reload`하세요. · RAM covers loaded packages only. Reload before measuring a fresh baseline.
- 전투 기록은 선택 기능입니다. 프레임 시간은 게임 전체를 반영하며 `CPU N/A`는 측정값이 없다는 뜻입니다. · Encounter recording is opt-in. Frame times cover the whole client. Unavailable CPU data does not imply zero usage.

<a id="help"></a>

## 문제 해결 · Troubleshooting

| 증상 · Symptom | 해결 방법 · Action |
|---|---|
| 글자가 깨짐 · Missing glyphs | `/dmin lang auto` → `/reload` |
| 아이콘이 사라짐 · Missing icon | `/dmin icon` |
| 기본 UI 전환 · Toggle Blizzard UI | `/dmin stock` |
| `NOT LOADED` | 선택 기능을 열고 다시 확인하세요. · Open the optional feature and check again. |
| `CPU N/A` | 측정값이 없습니다. · CPU data is unavailable. |

**오류 신고 · [Report an issue](https://github.com/hosungsss/DunningUI-Season4/issues)**
게임 빌드, 언어, 재현 순서와 `/dmin export` 결과를 첨부하세요. 공개 전에 개인정보를 지워 주세요.
Include your game build, locale, reproduction steps and `/dmin export` output. Remove personal details before posting.

**이전 버전 복원 · Rollback**
게임을 종료하고 백업한 애드온 폴더와 WTF를 함께 복원하세요.
Exit WoW and restore both your saved AddOn folders and WTF backup.

<a id="verify"></a>

## 성능 측정 · Performance

`/dmin export`로 모듈별 메모리를 확인합니다. HUD를 켜고 비전투 상태에서 65초 후 다시 실행하세요. `/dmin bench`는 8개 모듈을 모두 불러옵니다. 전투 전 `/dmin combat`을 실행하고 끝나면 `/dmin combat report`를 사용하세요.

Use `/dmin export` twice, 65 seconds apart with the HUD on outside combat. `/dmin bench` loads all eight packages. Arm one encounter with `/dmin combat`, then use `/dmin combat report`.

## 개발 및 검증 · Verification

Python 3.12 · lupa 2.8 · Lua 5.1

~~~sh
python -m pip install lupa==2.8
python -B offline.py shortcheck.py
~~~

[검증 로그 · Test results](reports/validated452.txt) · 단축 회귀 시험 38개 통과. 기존 메모리 기준 초과. 실전 CPU와 12.2.0은 추가 검증이 필요합니다.  
All 38 shortened regression suites passed. Memory exceeds the existing budgets. Live CPU and 12.2.0 compatibility remain unverified.

## 버전 이력 · Release history

| 버전 · Version | 변경 사항 · Changes |
|---|---|
| [v4.5.2](RELEASE452.md) | Core 7.0 · 설정 복제 및 전투 계측 최적화 / Snapshot and combat sampling improvements |
| [v4.4.2](RELEASE442.md) | Core 6.1 · 자동 계측 초기화, 공용 UI / Sampling reset and shared UI |
| [v4.3.0](RELEASE430.md) | Core 5.5 · 모듈별 메모리 측정 및 전투 보고서 / RAM by package and combat reports |
| [v4.1.0](RELEASE410.md) | 사전 릴리즈 · Core 5.0, Vendor Engine 3.0 |
| [v4.0.0](RELEASE400.md) | 첫 정식판 · First stable release, Core 4.4 |
| [Alpha 4.1](RELEASE41.md) | Core 4.4 · Recovery and triage |
| [Alpha 4.0](RELEASE40.md) | Combat profiling |
| [Alpha 3.9](RELEASE39.md) | Core 4.2 |
| [Alpha 3.8](RELEASE38.md) | 사용자 오류 신고와 중복 집계 · Community reports and deduplication |
| [Alpha 3.7](RELEASE37.md) | Core 4.0 |
| [Alpha 3.6](Alpha36.md) | RAM benchmark |
| [Alpha 3.5](https://github.com/hosungsss/DunningUI-Season4/releases/tag/v4.0.0-alpha.3.5) | 12개 언어, 자동 감지, 계정 공통 선택 · 12 languages, automatic detection and account-wide selection |
| [Alpha 3.4.1](https://github.com/hosungsss/DunningUI-Season4/releases/tag/v4.0.0-alpha.3.4.1) | 정보 메뉴에서 공식 주소 복사 · Copy the repository URL from About |
| Alpha 3.4 | 미니맵 메뉴, 전문화 연결, 메모리 합산 · Minimap shortcuts, specialization binding and combined memory reporting |

[CHANGELOG.md](CHANGELOG.md) · [All releases](https://github.com/hosungsss/DunningUI-Season4/releases) · [Season 3](https://github.com/hosungsss/DunningUI)
