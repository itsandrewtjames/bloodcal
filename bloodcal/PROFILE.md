# M1 Max calendar comparison

## Standalone build with both windows open

On the M1 Max, three fresh installations of the standalone build used a median **347.4 MiB PSS combined**. The native window showed its connections panel next to Full Calendar, with one synthetic event and an on-device task list. The separately built engine includes WebKit. Use the combined figures when estimating the cost of keeping both windows open.

| Run | Native Blood, MiB | Full Calendar, MiB | Combined, MiB |
| --- | ---: | ---: | ---: |
| 1 | 40.2 | 306.6 | 346.8 |
| 2 | 41.3 | 306.1 | 347.4 |
| 3 | 40.2 | 307.6 | 347.8 |

[Reproduce the test](test-standalone) with `./test-standalone` after building. It samples proportional memory from Linux smaps_rollup for both window process trees 1.5 seconds after the second window's IPC socket becomes available. Both windows share a 1280 × 850 headless Sway output. These are short startup snapshots. Display size, event count and timing differ from the earlier comparison below, so the figures cannot establish a performance advantage over OmaCal.

## Earlier native-only comparison

BloodCal at `7f53e2a` ran through wgpu and the Asahi Vulkan driver. Aurora recorded fragment work in every trial. Both applications drew event titles in month view. BloodCal used its local calendar with the OmaCal connection disabled.

## Five runs per app

Values are medians with observed minimum and maximum in parentheses. In the [individual measurements](measurements.csv), `auto` means BloodCal with automatic renderer selection and `oma` means OmaCal 6.20.0.

| Metric | BloodCal | OmaCal |
| --- | ---: | ---: |
| Launch to mapped window | 60 ms (55–85) | 230 ms (219–237) |
| Idle CPU | 0.00% | 0.50% (0.25–0.50) |
| Month navigation CPU | 0.67% | 17.58% (17.22–17.93) |
| Idle proportional memory, MiB | 36.47 (36.32–36.66) | 323.97 (321.69–335.48) |
| Idle RSS, MiB | 50.27 (50.09–50.42) | 486.77 (484.67–499.55) |
| Proportional memory one second after navigation, MiB | 36.47 (36.32–36.66) | 330.93 (328.49–342.72) |
| Resident graphics allocations, MiB | 132.77 | 370.43 (364.61–380.39) |
| Fragment engine time over idle and navigation, ms | 66.05 (60.98–67.25) | 23.21 (22.50–23.77) |
| Idle threads | 4 | 90 (90–94) |
| Processes | 1 | 3 |

BloodCal used less CPU and process memory during this workload. It accumulated more GPU fragment time. These counters alone cannot establish frame rate, battery life or total energy use.

## How the comparison ran

- Apple M1 Max, ARM Linux, Aurora and Mesa Borealis. Blood 0.0.19 and wgpu-native 29.0.1.1. Each application ran alone on an isolated Sway Wayland output at 845 × 1061 logical pixels with 2× scaling.
- Each round launched BloodCal first and OmaCal second. Both calendars held 100 synthetic events with matching titles and start times in December 2026, in local JSON and SQLite respectively. OmaCal ran from its extracted AppImage with an isolated home and private D-Bus session. Its first-run startup preference prompt was visible.
- Startup includes launcher overhead and ends when Sway reports a mapped window. Rendering and input readiness can take longer.
- Each run visited January and returned to December for warm-up. After four seconds idle, the driver sent 15 pairs of next and previous month commands over six seconds, then waited one second. It used Page Down and Page Up in BloodCal and L and H in OmaCal. In all ten trials the January screenshot differed from December and the final image matched the starting image.
- CPU uses one core as 100%. A zero means no CPU ticks were detected in that short interval. Process totals cover the window process and descendants including WebKit, excluding launchers, the compositor and session services. PSS apportions shared pages. RSS can count them multiple times. Aurora resident allocations sampled after warm-up count each DRM client once and may overlap process memory. Do not add them to PSS.

The [earlier prototype profile](PROFILE-INITIAL.md) measured a simpler month view and used different sampling intervals. Neither test included live sync, connected account operations or background services. See the [feature comparison](PARITY.md) for differences that affect the workload.
