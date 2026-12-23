# BloodCal

BloodCal is a native Blood calendar for Linux. It stores local events and tasks separately from OmaCal. You can also connect it to an installed OmaCal account through the OmaCal CLI. [Compare features](PARITY.md) and [see the M1 Max measurements](PROFILE.md).

## Open your calendar

Run `./run-linux` after building. If you installed the launcher, run `bloodcal`.

| Action | Keys |
| --- | --- |
| Day, week, month, year, big year | 1 to 5 |
| Previous or next period | H or L, Page Up or Page Down |
| Previous or next day | B or W, left or right arrow |
| Previous or next event | K or J |
| Today | T or Home |
| Create or quick create | N or Q |
| Open, save, or go back | Enter, Ctrl+Enter, Esc |
| Search, list upcoming events, or manage tasks | /, F, X |
| Link or disconnect OmaCal | G |
| Commands or settings | Ctrl+K or comma |
| Help, refresh, or fullscreen | F1, F5, F11 |

Press Q and type `Team lunch tomorrow at 12pm`. Review the proposed event and save it. Drag a calendar item to preview a change before saving. For a repeating local item, open it to choose one occurrence or the entire series.

Settings controls the starting view, the number of days in a week, duplicate meetings, completed tasks and local reminders. Search covers the selected year. Use `location: office` to search by place. List shows 90 days from the selected date. Reminders use `notify-send` while the window is running.

## Manage local data

Run `./run-linux --help` for the CLI reference. Commands such as `agenda`, `events`, `tasks` and `search` accept `--json`. Local IDs survive deletion of other events.

```sh
./run-linux events create --title "Team review" --date 2028-02-29 --start 09:15 --end 10:00
./run-linux events list --from 2028-02-01 --to 2028-03-31 --json
./run-linux tasks add "Prepare notes" --due 2028-02-28
./run-linux export > calendar.ics
./run-linux import another-calendar.ics
```

Subscribe with `./run-linux subscribe NAME HTTPS_URL`. List feeds with `subscriptions`, refresh them with `sync`, and remove a feed with `unsubscribe NAME`. Press F5 to reload the cache in an open window. Feeds are read-only. Only supply URLs you trust. Subscription URLs are stored locally in plain text.

The local data folder is `$XDG_DATA_HOME/bloodcal` or `~/.local/share/bloodcal`. Back it up before moving to a different machine. Import and export cover local items. The iCalendar parser accepts floating local times, single-day all-day events, tasks and simple daily, weekly, monthly or yearly recurrence. It rejects unsupported time zones, UTC event times, overnight events and complex rules. A failed sync leaves the last valid feed available.

## Connect OmaCal

Set up accounts in OmaCal. Check that `omacal calendars --json` works in the same environment that starts BloodCal. Press G to connect for this session. Local remains the default destination. The event editor lets you choose a connected calendar. F5 refreshes the view. Press G again to disconnect.

The connection uses the installed OmaCal CLI and its existing credentials. Keep OmaCal running for remote writes. Guest-free timed meetings that you organize can be edited after a fresh check. Linked repeating edits affect the selected occurrence. Invitations require confirmation before a response is sent. If a write times out, check the original calendar before retrying.

## Build and verify on Linux

Install [Blood 0.0.19](https://github.com/anomalyco/blood/releases/tag/v0.0.19), Clang 16 or later, LLD, GNU patch, and the Wayland, xkbcommon, XCB, XCB RandR, HarfBuzz, FreeType, Fontconfig and Vulkan development packages. Extract the matching [wgpu-native v29.0.1.1 release](https://github.com/gfx-rs/wgpu-native/releases/tag/v29.0.1.1) under `~/.local/opt/bloodcal` or export `WGPU_PREFIX` pointing to a directory containing `include/webgpu/` and `lib/libwgpu_native.so`.

```sh
./build-linux
./test-cli
./test-commands
./test-transfer
./run-linux
```

The build typechecks the locked dependencies, stages their sources in a temporary directory and compiles them together with the app. This works around Blood 0.0.19 rejecting the UI toolkit's inline ELF declarations when compiled as an external dependency. Unit tests run before linking the GPU renderer. The CLI and transfer tests use Python 3 and run against the final binary with an isolated data directory.

## Linux graphics

`./run-linux` tries hardware Vulkan first. On Apple silicon systems using the Aurora kernel driver and Asahi ICD, the launcher opts this app into wgpu's support for drivers reporting a zero Vulkan conformance version. This is needed for the tested Borealis driver on the M1 Max. It may expose driver issues. The build applies the change only to the staged UI source. System graphics settings are unchanged.

If opening a window returns status 2, auto mode retries with Mesa Lavapipe when installed at `$WGPU_PREFIX/usr/share/vulkan/icd.d/lvp_icd.json`. Explicit Vulkan driver settings take precedence in auto mode and disable the retry.

```sh
# Verify the device selected by Vulkan
VK_LOADER_DEBUG=driver ./run-linux

# Force a specific renderer for diagnosis
BLOODCAL_RENDERER=apple ./run-linux
BLOODCAL_RENDERER=software ./run-linux
```
