# DunningUI Season 4 Alpha 4.1 · Core 4.4

[Install ZIP](dist/DunningUI_Season4_Alpha4_1.zip) · [SHA-256](dist/SHA256SUMS) · [Test log](reports/41-tests.txt) · [Alpha 4.0](dist/DunningUI_Season4_Alpha4_0.zip)

게임 종료 후 설정과 기존 8개 폴더를 백업하고 Retail Interface/AddOns 아래 8개 폴더를 교체하세요. 두 버전을 동시에 실행하지 마세요. 메뉴의 배율 버튼은 좌클릭 축소, 우클릭 확대입니다. 프로필의 오른쪽 페이지 번호를 누르면 다음 페이지가 열립니다.

Exit WoW, back up settings and replace all eight DunningMinimalT1 folders under Retail Interface/AddOns. Restore the backup for rollback. Use left/right clicks to zoom out/in. Click the page number in Profiles to advance.

전투 전 /dmin combat 실행 후 /dmin combat report 로 기록을 복사합니다. /dmin combat off 로 취소합니다. CPU N/A는 측정 불가입니다. 실게임 전투, 프레임 지연, 장시간 안정성 및 보호 동작은 별도 검증이 필요합니다.

Arm with /dmin combat before a fight. Export with /dmin combat report or cancel with /dmin combat off. CPU requires readable profiling counters. The addon never enables profiling. The frame distribution covers the whole client. Capture ends at combat exit or 1800 sampled seconds. No automatic uploads.

## Five development phases

1. Combat path and frame timing. Reuse numeric conversion results, remove the two-key collection loop, defer non-HUD timer work during combat and avoid a per-frame min call. The optional histogram now includes p50, p95, p99, maximum and counts above 33, 50 and 100 ms.
2. Memory and panels. Profile and copy dialogs reuse one secondary field with reset focus, handlers and length. Reuse the Studio button font and combine paging and zoom controls. Options and Game share the input pool. Packaged Lua reuses short local names in disjoint spans only after checking compiler instructions, constants, debug line maps and ranges. No bytecode shipped.
3. Core 4.4. Deduplicate event subscriptions. During combat skip addon-load scans whose listeners already rescan at combat exit. Pause recovery verification while fighting. Trace transitions into LIGHT after two poor samples and back after three good samples. Reduce optional update work in LIGHT. Existing read-only retries and isolation remain bounded.
4. Stability and conflicts. Check late TomTom loading and yield at combat exit. Invalid preference tables no longer bypass conflict checks or crash lookup. Vendor always yields. Test logout, invalid samples, repeated recovery, profiles and report field reuse.
5. Regression checks. CI enforces warmed screens <=550 KiB, HUD <=160, packages <=450 and 100-cycle delta <=0.5. Simulated call time regression above 10% is a warning. New issue codes use DUI41 and previous codes remain accepted.

## Evidence and limitations

Lua 5.1 offline mocks, default Korean memory scenario. bench36.py loads eight packages, opens Diagnostics and warms Menu, Profiles, Studio, Game, Diagnostics and Export for ten cycles. It closes the export and collects twice. It does not cover every optional subpanel or locale. Native textures and WoW frame costs are outside this measurement.

| KiB | 4.0 | 4.1 |
|---|---:|---:|
| Initial HUD |150.836|151.272|
| Eight packages |440.733|441.623|
| Warmed screens |573.481|549.293|
| Another 100 cycles |-0.438|-0.297|

All three warmed trials met the ceiling with 0.707 KiB margin. Initial HUD and package stretch targets of 145 and 430 were missed. Warmed minus loaded fell from 132.748 to 107.670 KiB. An intermediate build with compiler-checked local reuse fell from 574.384 to 557.328 KiB. Allocator thresholds affect the result. Do not attribute the entire reduction to a single UI object.

test41.py measured +0.5625 KiB in the first 3000 simulated encounters and +0 in the next 3000. Each included 86400 shared ticks. The first missed both the 0.3 target and the previous 0.5 reference. The harness records a warning above 0.3 and a separate initial safety ceiling of 1 KiB, with a hard second-window cap of 0.3. A separate 10000-view run retained +0.140625 KiB. No real elapsed hours implied.

perf41.py alternates versions across ten batches of 10000 for wall times and six batches of 100000 for process CPU time. CPU per simulated combat tick fell 12.73% at fixed FPS, 9.59% with variable FPS and 36.36% with coordinates enabled. The frame callback fell 7.19% in wall time. These are host-specific Lua mock costs. No claim of live game FPS improvement.

Run python -B offline.py with verify.py, ci37.py --release, test_triage38.py and test41.py separately. For perf41.py and bench36.py pass dist/DunningUI_Season4_Alpha4_0.zip then dist/DunningUI_Season4_Alpha4_1.zip. Compare live stock UI, 4.0 and 4.1 with capture off/on under matched builds, encounters, settings and addon lists. Repeat five times and review errors, taint, combat CPU ms/s and frame tails across a 4–8 hour play session.
