<p align="center"><img src="Icon.png" width="96" height="96" alt="DunningUI"></p>

# DunningUI · Season 4

[Alpha 3.9 · Core 4.2 · 12 locales](RELEASE39.md)

/dmin bug — 공개 신고 링크를 복사해 브라우저에서 직접 제출하세요. 게임 내 자동 전송은 없습니다. 400 KiB 목표 미달로 시험판만 배포합니다.

Copy the voluntary public issue link with /dmin bug. Submit manually in your browser. This test build exceeds the 400 KiB release target.

**Alpha 3.9** · WoW Retail 한밤 / Midnight · `12.1.7.71586` · Interface `120107` · Pre-release

블리자드 기본 화면을 유지하면서 FPS와 지연 시간을 확인하고, 창 위치와 전문화별 설정을 관리하세요.
Keep the Blizzard interface, track FPS and latency, and manage window positions and profiles for each specialization.

**[설치 ZIP 다운로드 · Download Alpha 3.9](dist/DunningUI_Season4_Alpha3_9.zip)**　[공식 Wiki · 12 languages](https://github.com/hosungsss/DunningUI-Season4/wiki)　[릴리즈 안내 · Release notes](https://github.com/hosungsss/DunningUI-Season4/releases/tag/v4.0.0-alpha.3.5)　[SHA-256](dist/SHA256SUMS)

[한국어](#ko) · [English](#en) · [Languages](#languages) · [Controls](#controls) · [Modules](#modules) · [Troubleshooting](#help) · [Verification](#verify)

**제작자** 아즈샤라 호드 더닝 · **Author** Dunning, Azshara Horde · [Google에서 더닝UI 검색](https://www.google.com/search?q=더닝UI)

<a id="ko"></a>

## 한국어

### 설치 및 업데이트

1. WoW를 종료하고 `WTF`와 기존 `DunningMinimalT1` 계열 폴더를 `AddOns` 밖에 백업하세요.
2. [설치용 ZIP](dist/DunningUI_Season4_Alpha3_9.zip)을 풀어 **폴더 8개**를 `World of Warcraft\_retail_\Interface\AddOns\` 바로 아래에 넣으세요. 업데이트할 때는 기존 8개 폴더를 교체하세요.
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
2. Extract the [installer ZIP](dist/DunningUI_Season4_Alpha3_9.zip) directly into `World of Warcraft/_retail_/Interface/AddOns/`. Replace all **eight folders** when updating. The GitHub source archives are for developers.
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

[12개 언어별 변경 사항과 설치 방법 · Localized release notes and installation](RELEASE39.md)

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

**GitHub 주소 복사 · Copy the GitHub URL**
D 좌클릭 → 정보 → Ctrl+C → Esc · Left-click D → About → Ctrl+C → Esc

```text
https://github.com/hosungsss/DunningUI-Season4
```

<a id="modules"></a>

## 폴더 구조 · AddOn folders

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

## 개발 및 검증 · Verification

[![Season 4 verification](https://github.com/hosungsss/DunningUI-Season4/actions/workflows/verify.yml/badge.svg)](https://github.com/hosungsss/DunningUI-Season4/actions/workflows/verify.yml)

Python 3.12 · Lua 5.1 via lupa 2.8

```sh
python -m pip install lupa==2.8
python -B offline.py verify.py
```

`out/`에 ZIP을 다시 빌드하고 22개 오프라인 시험을 실행합니다. 실게임에서 언어별 글꼴, 줄바꿈, 전투 전환은 추가 확인이 필요합니다.
The verifier rebuilds the ZIP in `out/` and runs 22 offline suites. Check font rendering, wrapping and combat transitions in the live client.

## 버전 이력 · Release history

| 버전 · Version | 변경 사항 · Changes |
|---|---|
| [Alpha 3.9](RELEASE39.md) | Core 4.2 · Recovery and triage |
| [Alpha 3.8](RELEASE38.md) | 사용자 오류 신고와 중복 집계 · Community reports and deduplication |
| [Alpha 3.7](Alpha37.md) | Core 4.0 |
| [Alpha 3.6](Alpha36.md) | RAM benchmark |
| [Alpha 3.5](https://github.com/hosungsss/DunningUI-Season4/releases/tag/v4.0.0-alpha.3.5) | 12개 언어, 자동 감지, 계정 공통 선택 · 12 languages, automatic detection and account-wide selection |
| [Alpha 3.4.1](https://github.com/hosungsss/DunningUI-Season4/releases/tag/v4.0.0-alpha.3.4.1) | 정보 메뉴에서 공식 주소 복사 · Copy the repository URL from About |
| Alpha 3.4 | 미니맵 메뉴, 전문화 연결, 메모리 합산 · Minimap shortcuts, specialization binding and combined memory reporting |

[CHANGELOG.md](CHANGELOG.md) · [All releases](https://github.com/hosungsss/DunningUI-Season4/releases) · [Season 3](https://github.com/hosungsss/DunningUI)
