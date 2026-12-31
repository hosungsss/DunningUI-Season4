# DunningUI Season 4 v4.4.2 · Memory Stabilization Edition

**Adaptive Core 6.1 · WoW Retail 12.1.7 (71586) · 아즈샤라 호드 더닝**

## 한국어
- 개인 프로필과 호환성 화면이 창을 공유합니다. 메뉴를 닫으면 검색어와 입력창 참조를 정리합니다.
- 자동 계측은 전체 모듈의 최근 유효 표본 5개에 대해 중앙값과 범위를 표시합니다. 전투 중에는 표본을 수집하지 않습니다.
- `/dmin bench reset`은 이전 비교 기준과 표본을 초기화하고 세션 통계는 유지합니다.
- 게임 종료 후 WTF와 기존 DunningMinimalT1 계열 폴더를 백업하세요. 설치 파일 **DunningUI_Season4_4.4.2.zip** 안의 8개 폴더를 `_retail_/Interface/AddOns`에 넣고 `/dmin`을 실행하세요.
- 비전투에서 HUD를 켜고 `/dmin bench` 후 5분 30초 뒤 `/dmin export`로 8/8, mask=255, last5를 확인하세요. 유효 표본이 부족하면 더 기다리세요.

## English
- Profiles and Compatibility share a window. Closing the menu clears the search text and editor references.
- Automatic sampling skips combat and reports the median and range of the last five valid full-load readings. `/dmin bench reset` clears the comparison baseline and sample window while retaining session totals.
- Exit WoW and back up WTF and the previous DunningMinimalT1 folders. Extract all eight folders from **DunningUI_Season4_4.4.2.zip** into `_retail_/Interface/AddOns`. Run `/dmin`.
- With the HUD enabled outside combat, run `/dmin bench`, wait about 325 seconds, then run `/dmin export`. Check for 8/8, mask=255 and last5. Allow extra time for skipped samples.

## 검증 및 제한 사항 · Validation and limits
단축 회귀 38/38, 화면 열기 1만 회 및 상점 방문 6만 회 모의시험 통과. 메모리 기준 미달. 인게임 750 KB, 전투 성능과 12.2.0 실서버 호환성은 미검증입니다.

Short regression suite 38/38, 10,000 simulated screen opens and 60,000 simulated merchant visits passed. Memory budgets were missed. Live 750 KB compliance, combat performance and live 12.2.0 compatibility remain unverified.

| Lua mock maximum across 12 locales | KiB | Goal |
|---|---:|---:|
| Core | 163.307 | 150 |
| All modules | 520.587 | 480 |
| Main screens | 636.626 | 610 |
| Extended screens | 682.804 | 650 |

Installer SHA-256 `9c7db60fd4fe4657a40b1ff28ef44c6919dfd4f076be87d1426960a1062da7c1`
