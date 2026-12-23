# M1 Max Linux profile

Five runs per app on December 23, 2026. The table shows medians and observed ranges. Raw results are available for [BloodCal](measurements-native.csv) and [OmaCal 6.20.0](measurements-omacal.csv).

| Metric | BloodCal | OmaCal |
| --- | ---: | ---: |
| Launch to mapped window, ms | 76 (71–92) | 202 (200–219) |
| Idle proportional memory, MiB | 47.13 (46.82–47.4) | 314.17 (313.62–314.26) |
| Idle resident memory, MiB | 87.55 (87.28–87.92) | 476.17 (475.6–476.22) |
| Idle CPU, % of one core | 0 (0–0.25) | 0.5 (0.25–0.75) |
| Month navigation CPU, % of one core | 0.67 (0.66–0.67) | 17.27 (17.23–17.74) |
| Proportional memory at end of navigation, MiB | 47.13 (46.82–47.4) | 335.2 (324.21–342.36) |
| GPU fragment time during navigation, ms | 46.481 (45.77–48.695) | 23.286 (22.761–23.977) |
| Idle threads | 5 | 91 (90–91) |
| Window processes including descendants | 1 | 3 |

BloodCal used less process memory and CPU on this workload. It accumulated more GPU fragment time. Fragment time measures work on one engine, so these readings cannot establish frame rate, battery life or total energy use.

## Method

- Apple M1 Max, 10 CPU cores, ARM Linux, Asahi graphics, Blood 0.0.19. The native window uses EGL and OpenGL ES. The harness verified the Apple M1 Max renderer and increasing DRM fragment counters in every BloodCal trial.
- An isolated headless Sway output used physical GPU acceleration at 1706 × 2138 with 2× scaling and a four-pixel logical border. Each app had 100 synthetic December events with matching titles and 30-minute durations. BloodCal used local JSON. OmaCal ran from the extracted AppImage with a temporary local SQLite calendar and a private D-Bus session. Its first-run login startup prompt was visible.
- Startup includes launcher overhead and ends when the compositor reports the mapped window. Five rounds alternated BloodCal and OmaCal. Each invocation used a new profile and compositor. An interrupted fourth OmaCal trial returned no measurement and was rerun. OmaCal first opened once to initialize its database before its timed launch. No active provider accounts, optional tray process, widget or sync jobs were included.
- After one forward and back warm-up, the harness sampled four idle seconds, then sent 15 pairs of next and previous month commands over about six seconds. It checked that the warm-up changed the image and that both returns matched the initial view. Page Down and Page Up drove BloodCal. L and H drove OmaCal.
- CPU uses Linux process ticks with one core at 100%. Zero indicates no measured ticks during the interval. PSS apportions shared pages. RSS can count them repeatedly. These numbers exclude the compositor, session bus and unrelated processes.

## Reproduce

From the built package, run `./profile-linux 5` with Sway, wtype and grim available. The script expects the M1 Max at /dev/dri/renderD128. For the paired comparison, set APP to the absolute path of the extracted OmaCal AppRun and run the following from the package directory. The comparison creates a fresh temporary database. Set BLOODCAL_CAPTURE to a PNG path to inspect the first trial.

```sh
set -e
for round in 1 2 3 4 5
do
    ./profile-linux 1 > "native-$round.csv"
    OMACAL_BENCH_APP="$APP" ./profile-linux 1 > "omacal-$round.csv"
done
```

## Limits of this comparison

The input driver paces commands roughly 190 ms apart. CPU and GPU measurements describe work at that pace. They do not measure maximum throughput. With four seconds of idle sampling a single CPU tick is about 0.25 percentage points. The elapsed navigation window includes the keyboard driver startup. Each desktop displays a different layout and OmaCal has an extra setup prompt. Neither test can predict memory use on a heavily populated account. The previous run used separate batches and reused each app’s session, so changes since that run cannot be attributed solely to application code.
