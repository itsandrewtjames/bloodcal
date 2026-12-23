# M1 Max desktop profile

BloodCal used the M1 Max through Vulkan. The loader identified the Apple M1 Max (G13C C0), and the Aurora DRM counters recorded vertex and fragment work during navigation. The default launcher also opened a hardware-accelerated window under Hyprland.

## Test conditions

- Apple M1 Max running ARM Linux with Aurora and Mesa Borealis. Blood 0.0.19 and wgpu-native 29.0.1.1.
- Isolated Sway Wayland output at 845 × 1061 logical pixels with 2× scaling. Each app ran alone on the test output.
- Each profile held the same 100 synthetic December 2026 events. No live account was connected. OmaCal 6.20.0 ran from its extracted AppImage with a private D-Bus session.
- Startup measures the median of five launches until the compositor reported a mapped window. It includes launcher overhead and does not measure when all events finish drawing.
- After a warm-up round trip, each app sat idle for 12 seconds, received 30 alternating next and previous month keys over six seconds, then settled for five seconds. We checked screenshots for December and January. CPU is a percentage of one core, measured over each interval. Memory readings are snapshots at the end of each interval.
- Process totals include the window process and its descendants, including OmaCal's WebKit processes. They exclude launcher shells, the compositor and the isolated D-Bus session. Proportional set size (PSS) divides shared pages among processes. RSS can double-count shared pages.

## Results

| Metric | BloodCal GPU | BloodCal software | OmaCal |
| --- | ---: | ---: | ---: |
| Median window map | 63 ms | 110 ms | 225 ms |
| Idle CPU | 0.08% | 0.08% | 0.25% |
| Navigation CPU | 0.33% | 71.95% | 17.38% |
| Idle PSS | 33.7 MiB | 128.6 MiB | 322.9 MiB |
| Idle RSS | 48.2 MiB | 176.5 MiB | 486.4 MiB |
| PSS after settling | 33.7 MiB | 128.6 MiB | 330.3 MiB |
| Idle threads | 4 | 27 | 77 |

Aurora also reported roughly 132 MiB of resident graphics allocations for BloodCal and 372 MiB for OmaCal, counting each DRM client once. GPU allocations use unified memory and can overlap with process mappings. Adding these numbers to PSS would risk double-counting.

## Limits

This measures the current implementations. BloodCal draws a dot on each occupied day and lists the selected day's events. OmaCal lays out event titles throughout the month, has a fuller interface and runs a WebKit process tree. The isolated OmaCal profile also displayed a first-run startup preference prompt. A single navigation trial cannot establish battery life, frame rate, or performance at feature parity.
