# BloodCal

BloodCal runs on Linux without an OmaCal installation. The native Blood window handles local calendars and shows connected events. Full Calendar provides account setup, sync, advanced editing and background reminders. It uses the MIT-licensed Rust and Svelte code in this fork. [Compare features](PARITY.md) and [see the M1 Max measurements](PROFILE.md).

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
| Manage connections and open Full Calendar | G |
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

## Full Calendar and accounts

Run `bloodcal full` or press **G**, then **Enter** in the native window. Choose **Connect calendar** to set up Google, iCloud, CalDAV or a WebCal feed. Accounts and credentials stay separate from other calendar applications. BloodCal never imports another application's credentials.

For Google, this source build needs your own Google desktop OAuth client. Enable the Calendar API for that client, download its desktop JSON file and run `bloodcal google-client /path/to/client.json`. This writes a private config file at `$XDG_CONFIG_HOME/bloodcal/config.toml` (default `~/.config/bloodcal/config.toml`) and refuses to overwrite an existing file. Sign in from Full Calendar. A running Secret Service is needed to retain account secrets.

In the native window press **G**, then **C** to show or hide connected calendars. This preference persists. Press **F5** to reload. Local remains the default destination for new events. Local JSON items stay in the native window. The Full Calendar database lives under `$XDG_DATA_HOME/com.bloodcal.app`. Use the connected calendar destination for items you want synced.

Keep Full Calendar running for sync, invitation responses, connected writes and account reminders. Closing its window can leave the service in the tray. Run `bloodcal engine --quit` to stop it. If a write times out, check the connected calendar before retrying. The native bridge waits synchronously for replies.

```sh
bloodcal engine cli-help
bloodcal engine calendars --json
bloodcal engine tasks --all --json
bloodcal engine doctor
```

The Omarchy widget is opt-in under Full Calendar settings. Its commands require `bloodcal-engine` on your desktop session's PATH.

## Build and verify on Linux

Install [Blood 0.0.19](https://github.com/anomalyco/blood/releases/tag/v0.0.19), Clang 16 or later, LLD, GNU patch, and the Wayland, xkbcommon, XCB, XCB RandR, HarfBuzz, FreeType, Fontconfig and Vulkan development packages. Extract the matching [wgpu-native v29.0.1.1 release](https://github.com/gfx-rs/wgpu-native/releases/tag/v29.0.1.1) under `~/.local/opt/bloodcal` or export `WGPU_PREFIX` pointing to a directory containing `include/webgpu/` and `lib/libwgpu_native.so`.

The bundled engine also needs Rust, Cargo, Node.js, npm, GTK 3, WebKitGTK 4.1 and the Tauri Linux build dependencies. The desktop smoke test uses Sway, grim, wtype, D-Bus and Python 3. Run these commands in the bloodcal directory.

```sh
./build-engine
./build-engine --test
./build-linux
./test-cli
./test-commands
./test-transfer
./test-standalone
./install-linux
bloodcal
```

The installer copies both programs, launchers, the wgpu library and a desktop entry under `~/.local` by default. Set `PREFIX` to select another installation prefix. Keep its `bin` directory on PATH. Rebuild and reinstall to update.

The native build typechecks the locked dependencies, stages their sources in a temporary directory and compiles them together with the app. This works around Blood 0.0.19 rejecting the UI toolkit's inline ELF declarations when compiled as an external dependency. Unit tests run before linking the GPU renderer. The CLI and transfer tests use Python 3 and run against the final binary with an isolated data directory.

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
