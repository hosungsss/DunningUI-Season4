# DunningUI Season 4 Alpha 4.0 · Core 4.3

[Install ZIP](dist/DunningUI_Season4_Alpha4_0.zip) · [SHA256](dist/SHA256SUMS) · [Evidence](reports/40-tests.txt) · [Alpha 3.9](dist/DunningUI_Season4_Alpha3_9.zip)

게임 종료 후 기존 설정과 8개 폴더를 백업하고 AddOns 아래 8개 폴더를 교체하세요. 구버전과 동시에 로드하지 마세요.
Exit WoW, back up settings and replace the eight DunningMinimalT1 folders under Retail Interface/AddOns. Restore the backup to roll back.

Studio 제목·버튼과 좌표를 두 줄로 분리했습니다. /dmin github 실행 후 Ctrl+C로 복사해 브라우저에 붙여 넣으세요.
Studio separates controls and coordinates. /dmin github selects the project URL. Copy with Ctrl+C and paste in your browser. No network calls or automatic submissions.

전투 전 /dmin combat 으로 한 전투만 기록합니다. /dmin combat off 로 취소하고 전투 후 /dmin combat report 로 결과를 복사합니다. CPU N/A는 측정 불가입니다.
Arm once before combat. Cancel with /dmin combat off. Export the last result with /dmin combat report. The sampler is session-only and stops at combat end, logout, invalid input or 1800 sampled seconds. No automatic profiling changes.

## Performance acceptance and field protocol

1. Combat CPU in ms/s uses the change in cumulative addon CPU across the same loaded count, divided by sampled seconds. Requires active scriptProfile and readable APIs. N/A on unavailable or decreasing counters. Profiling adds overhead.
2. Whole-client frame intervals use nearest-rank p95/p99 rounded up to ms, overflow above 250, plus count above 50 ms. Not attributable solely to this addon.
3. Lua errors and blocked/forbidden actions must be zero. Check client error and taint logs as well as /dmin export.
4. Retained growth <=0.5 KiB after warmup in Lua 5.1. Repeat after a real multi-hour session before signoff.
5. Compare core event and shared tick counts per second under matching encounters. Start event excluded, end included.
6. Combat OnUpdate must be absent at rest. No new permanent timer. Reuse a single sampler frame.
7. perf40.py checks transient heap change over 1000 simulated ticks with offline GC paused. No in-game forced GC.
8. /dmin export includes PLAYER_LOGIN handler duration when the clock is available. This excludes loading screens and other addons.
9. Repeat alone and alongside other UI addons. Check /dmin check, protected actions, vendor and coordinates. Recovery defers API rebinding in combat or without guards. Recheck after combat with three successful samples.
10. Offline KiB ceilings for HUD, eight packages and warmed screens are 160, 450 and 580. 400 is advisory. Use /dmin bench after a fresh login for live comparisons.

Compare 3.9 and 4.0 on the same build, character, graphics settings and encounter. Alternate versions for at least five runs each. Use the same external profiler for both versions, then check 4.0 with its sampler on and off. Compare medians and upper tails. Investigate repeatable regressions. Live CPU, frame intervals, taint, conflicts and multi-hour stability remain unverified.

## Offline evidence

Run python -B offline.py verify.py, ci37.py --release and test_triage38.py separately. Run perf40.py and bench36.py through the same wrapper with both ZIP paths. Lupa Lua 5.1 mocks only. Wall time is the median of nine batches of 10,000 shared ticks with the recorder off. No FPS claim.

| KiB | 3.9 | 4.0 |
|---|---:|---:|
| HUD |148.295|150.836|
| All packages |432.801|440.733|
| Warm screens |549.549|573.481|
| 100 additional cycles |-0.438|-0.438|

The higher warmed footprint remains a tradeoff. 960 simulated encounters and 28,800 subsequent ticks retained 0.422 KiB after collection. No real-time duration implied.
