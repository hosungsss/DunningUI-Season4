# DunningUI Season 4 Alpha 3.6 검증 기록

2026-12-27 · 한밤 Retail 120107 및 PTR 120200 시험 후보

## 설치 및 복구

게임을 종료하고 기존 DunningMinimalT1 및 DunningMinimalT1_* 7개 폴더와 WTF 설정을 별도 장소에 백업한다. 이전 폴더를 AddOns 밖으로 옮기고 dist의 설치 ZIP에 있는 8개 폴더를 해당 클라이언트의 Interface/AddOns에 푼다. 3.5와 폴더명 및 저장 변수를 공유하므로 동시에 설치하지 않는다. 복구하려면 게임 종료 후 3.6 폴더를 빼고 백업한 폴더와 설정을 되돌린다.

## 클라이언트 계측

1. 다른 애드온을 끈 동일 캐릭터, 장소, 그래픽 설정으로 비교한다. 전투 밖에서 /reload 직후 메뉴를 열기 전 /dmin bench 를 입력한다. 미니맵 D 우클릭의 RAM 버튼은 메뉴 모듈이 이미 적재되므로 시작 개수가 다를 수 있다.
2. Ctrl+C로 결과를 복사한다. base는 최초 시점, load는 최초 8개 적재 표본과 base의 차이, repeat는 현재와 최초 8개 표본의 차이다. 시작 시 이미 8개면 load는 N/A다. 측정 직후에는 임시 할당도 포함된다. 8개 로드와 모든 기능 활성화는 구별한다.
3. 설정, 프로필, Studio, 게임 설정, 진단, 내보내기를 반복하고 같은 대기 시간 후 /dmin bench 를 재실행한다. /dmin bench reset은 기준만 지운다. 초기 적재부터 다시 재려면 /reload 한다. CPU 프로파일링이 꺼져 있으면 CPU N/A가 정상이다.
4. 대도시, 쐐기돌, 공격대에서 각각 3회 이상 진행하고 전투 종료 후 계측한다. Lua 오류, 보호 동작 차단, 화면 이상 및 사용 언어를 함께 기록한다. 게임 내 강제 GC는 사용하지 않는다.

## 결과와 한계

Python 3.12, lupa 2.8 Lua 5.1, koKR 모의 환경에서 배포 ZIP별 독립 VM 3회. 모의 API 설치 후 애드온 로드 직전을 0으로 잡고 단계별 2회 수집 후 Lua 힙 순증가량을 측정했다. 프레임 모형 및 실행 상태를 포함한다. 실제 WoW 메모리, 순수 코드 크기 및 최대 사용량은 별도 지표다. 화면 6종 10회 예열 후 100회 반복. 상세 결과는 bench.txt와 verify.log에 있다.

| 누적 KiB | 3.5 | 3.6 |
|---|---:|---:|
| Core |143.812|147.814|
| Shared |177.371|181.284|
| Options |244.432|248.452|
| Game |312.380|316.388|
| Studio |352.603|356.610|
| Utility |397.329|401.384|
| Bags |398.896|402.950|
| Diagnostics |428.301|432.363|
| 예열 후 |545.148|549.345|
| 100회 후 변화 |−0.297|−0.156|

전체 400 KiB 미달성. 100회 증가량 0.5 KiB 이내. 화면 1회 갱신당 RAM 조회 16→8. 조회 횟수는 모의 API에서 계산했다. 장시간 안정성, 실게임 CPU 및 PTR 전투는 미검증이다.

## 재현

- python -B offline.py verify.py
- python -B offline.py bench36.py <3.5설치ZIP> dist/DunningUI_Season4_Alpha3_6.zip
- python -B offline.py api36.py <Blizzard_APIDocumentationGenerated 폴더>

## 패치 대응

[Gethe UI 소스](https://github.com/Gethe/wow-ui-source/tree/ptr2/Interface/AddOns/Blizzard_APIDocumentationGenerated)의 live 12.1.7.71586 및 ptr2 12.2.0.71601에서 AddOns, CVar, Container, MerchantFrame, Map, SpecializationInfo 문서 내용이 일치했다. api36.py에 LF 기준 SHA-256을 보관했다. 누락 또는 변경 시 종료 코드 2로 점검을 요청한다. 문서가 같아도 실행 조건, Secret Value, 전투 보호가 바뀔 수 있다.

1. 패치 전후 /dmin snapshot 결과를 각각 저장한다. /dmin report 로 경로 변경과 영향을 받는 모듈을 확인한다.
2. API.lua에 등록한 후보 경로만 탐색한다. 반환형, 보호 조건, 쓰기 부작용을 확인한다. Loader.lua의 빌드 정책으로 120107/71586에서만 게임 설정 쓰기와 자동 판매 및 수리를 허용한다. PTR은 시험 상태로 유지한다.
3. 오류가 반복되면 기존 코어의 제한된 재시도와 격리를 이용한다. 판매나 수리 같은 작업은 자동 재실행하지 않는다. 변경된 의미를 임의로 추측하거나 외부 Lua를 내려받아 실행하지 않는다.
4. 새 빌드의 실제 인게임 검증과 회귀 시험을 통과한 뒤 정책, TOC, 문서 지문을 함께 갱신한다. 새 확장팩에서 로딩 자체가 차단되면 먼저 배포 파일을 갱신해야 한다.
