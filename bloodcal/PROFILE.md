# M1 Max Linux profile

Five runs per app on December 23, 2026. The table shows medians and observed ranges. Raw results are available for [BloodCal](measurements-native.csv) and [OmaCal 6.20.0](measurements-omacal.csv).

| Metric | BloodCal | OmaCal |
| --- | ---: | ---: |
| Launch to mapped window, ms | 65 (62–78) | 218 (201–226) |
| Idle proportional memory, MiB | 40.11 (39.88–46.73) | 313.53 (312.17–314.32) |
| Idle resident memory, MiB | 79.98 (79.8–87.19) | 474.85 (473.73–475.6) |
| Idle CPU, % of one core | 0 (0–0.25) | 0.5 (0.25–0.5) |
| Month navigation CPU, % of one core | 0.67 (0.5–0.83) | 17.41 (17.2–17.56) |
| Proportional memory at end of navigation, MiB | 40.11 (39.88–46.73) | 334.92 (327.07–343.63) |
| GPU fragment time during navigation, ms | 47.165 (46.66–47.613) | 23.564 (22.945–23.891) |
| Idle threads | 5 (5–6) | 91 (90–91) |
| Window processes including descendants | 1 | 3 |

BloodCal used less process memory and CPU on this workload. It accumulated more GPU fragment time. Fragment time measures work on one engine, so these readings cannot establish frame rate, battery life or total energy use.

## Method

- Apple M1 Max, 10 CPU cores, ARM Linux, Asahi graphics, Blood 0.0.19. The native window uses EGL and OpenGL ES. The harness verified the Apple M1 Max renderer and increasing DRM fragment counters in every BloodCal trial.
- An isolated headless Sway output used physical GPU acceleration at 1706 × 2138 with 2× scaling and a four-pixel logical border. Each app had 100 synthetic December events with matching titles and start times. BloodCal used local JSON. OmaCal ran from the extracted AppImage with a temporary local SQLite calendar and a private D-Bus session. Its first-run login startup prompt was visible.
- Startup includes launcher overhead and ends when the compositor reports the mapped window. The apps ran in separate batches. Both used temporary profiles. No active provider accounts, optional tray process, widget or sync jobs were included.
- After one forward and back warm-up, the harness sampled four idle seconds, then sent 15 pairs of next and previous month commands over about six seconds. It checked that the warm-up changed the image and that both returns matched the initial view. Page Down and Page Up drove BloodCal. L and H drove OmaCal.
- CPU uses Linux process ticks with one core at 100%. Zero indicates no measured ticks during the interval. PSS apportions shared pages. RSS can count them repeatedly. These numbers exclude the compositor, session bus and unrelated processes.

## Reproduce

From the built package, run `./profile-linux 5` with Sway, wtype and grim available. The script expects the M1 Max at /dev/dri/renderD128. For the comparison only, set OMACAL_BENCH_APP to the absolute path of the extracted OmaCal AppRun and run the same command. The comparison creates a fresh temporary database. Set BLOODCAL_CAPTURE to a PNG path to inspect the first trial.
