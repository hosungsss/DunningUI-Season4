## v4.5.2 · 2027-01-02

[메모리 및 안정성 개선 · Memory Optimization & Stability](RELEASE452.md)

## v4.4.2 · 2027-01-01

[공유 창과 자동 계측 개선 · Shared UI and memory sampling](RELEASE442.md)

# [v4.3.0](RELEASE430.md) · 2026-12-31

Core 5.5 · 모듈별 메모리 측정, 공용 UI 객체 추적 및 전투 보고서 개선.  
Per-package memory tracking, pooled widget counts and combat reports. See the linked notes for measurement limits.

# v4.1.0 · 2026-12-28 · Pre-release

**Core 5.0 · Vendor Engine 3.0**

/dmin caps 로 빌드와 API 상태를 확인하고 /dmin vendor 로 자동 수리 및 잡템 판매 결과를 확인하세요. Shift를 누르고 상점을 열면 자동 처리를 건너뜁니다. 개인 자금만 사용합니다. READ_ONLY에서는 자동 거래, CVar 쓰기와 삭제 문구 입력을 차단합니다.

Use /dmin caps for build and API checks and /dmin vendor for repair and junk sale status. Hold Shift when opening a merchant to skip automation. Repairs use personal funds only. READ_ONLY blocks automated trades, CVar writes and deletion text entry.

Back up WTF and the eight addon folders, then extract DunningUI_Season4_4.1.0.zip into _retail_/Interface/AddOns. 게임 종료 후 WTF와 기존 폴더 8개를 백업하고 설치 ZIP을 풀어 주세요.

[Validation](VALIDATION410.md) · [10 focused suites](reports/validated410.txt) · [Simulation](reports/metrics410.txt). Live transactions, memory, combat protection and full endurance testing remain unverified. 실서버와 장시간 전체 검증은 남아 있습니다.

# v4.0.0 · 2026-12-27

[첫 정식판 · First stable release](RELEASE400.md) — Core 4.4, 12 languages, Studio, profiles and combat diagnostics. Feature parity with [Alpha 4.1](RELEASE41.md).

[Alpha 4.0](RELEASE40.md) · Combat profiling

# Alpha 3.9 · Core 4.2

[연속 복구 검증과 버전별 신고 집계 · Recovery checks and versioned issue groups](RELEASE39.md)

# Alpha 3.8 · Core 4.1

[사용자 신고 및 중복 집계 · Community reporting and deduplication](RELEASE38.md)

[Alpha 3.7](Alpha37.md) · [Alpha 3.6](Alpha36.md)

# 변경 이력 / Changelog

[3.5 · 12 languages](https://github.com/hosungsss/DunningUI-Season4/releases/tag/v4.0.0-alpha.3.5) · [3.4.1](https://github.com/hosungsss/DunningUI-Season4/releases/tag/v4.0.0-alpha.3.4.1)

## Alpha 3.5 · 2026-12-27

12개 언어와 계정별 선택 메뉴를 추가했습니다. / Added 12 interface languages and an account-wide selector.



## 4.0.0-alpha.3.4.1 · 2026-12-27

- 정보 메뉴에서 시즌 4 주소를 자동 선택합니다. / About selects the Season 4 URL for copying.

~~~text
https://github.com/hosungsss/DunningUI-Season4
~~~

## 4.0.0-alpha.3.4 · 2026-12-27

- 미니맵 아이콘에서 설정, 빠른 메뉴, Studio와 진단을 엽니다. / Open settings, shortcuts, Studio and diagnostics from the minimap.
- 저장된 프로필을 선택해 현재 전문화에 연결하고 즉시 적용합니다. / Select, bind and apply a saved profile to the current specialization.
- 내보낸 RAM·CPU에 로드된 패키지 수와 합계를 표시합니다. / Exports report loaded package counts and combined resource use when available.
- RC1과 기능은 동일하며 버전 표기와 안내문을 확정했습니다. / Finalizes RC1 version strings and documentation without gameplay changes.

## Alpha 3.3 TEST 1

- 시즌 4 테스트 설정을 분리하고 로고와 제작자를 반영했습니다. / Isolated test settings and added branding and author credits.
- 이전 내보내기의 RAM 값은 코어만 측정했습니다. / Earlier exported memory readings covered only the core.
