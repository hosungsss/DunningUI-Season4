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

## SHA-256
`f3474735ea33e8278afc987d68a7b6824d476d1f7bb0fc1a0110f75b3824bca2`
