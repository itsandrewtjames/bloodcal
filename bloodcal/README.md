# BloodCal

A native Linux month calendar written in Blood. The original OmaCal app remains in the parent directory for comparison. BloodCal uses the Blood UI toolkit and its native Linux host. It runs independently of OmaCal.

## Run

From this directory, run `./run-linux` after building. Use the arrow keys to select a date, Page Up and Page Down to change months, and Home to return to the launch date. A dot marks dates with events. Select one to see its agenda in time order.

Manage local events from the terminal. Times use the 24-hour clock and stay on the date entered. Reopen the window to load changes.

```sh
./run-linux add 2028-02-29 09:15 "Team review"
./run-linux list
./run-linux remove 1
```

Use the index from a fresh list when removing an event. Indices change after removal. Data lives in `$XDG_DATA_HOME/bloodcal/events.json` or `~/.local/share/bloodcal/events.json`. BloodCal reads the current Omarchy palette at launch and uses a dark fallback. It does not read calendar accounts, tokens or OmaCal's database.

## Build and verify on Linux

Install [Blood 0.0.19](https://github.com/anomalyco/blood/releases/tag/v0.0.19), Clang 16 or later, LLD, GNU patch, and the Wayland, xkbcommon, XCB, XCB RandR, HarfBuzz, FreeType, Fontconfig and Vulkan development packages. Extract the matching [wgpu-native v29.0.1.1 release](https://github.com/gfx-rs/wgpu-native/releases/tag/v29.0.1.1) under `~/.local/opt/bloodcal` or export `WGPU_PREFIX` pointing to a directory containing `include/webgpu/` and `lib/libwgpu_native.so`.

```sh
./build-linux
./test-cli
./run-linux
```

The build typechecks the locked dependencies, stages their sources in a temporary directory and compiles them together with the app. This works around Blood 0.0.19 rejecting the UI toolkit's inline ELF declarations when compiled as an external dependency. Unit tests run before linking the GPU renderer. The CLI smoke tests run against the final binary with an isolated data directory.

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

## Remaining work

The current build supports local single events. In-window editing, recurrence, reminders, additional calendar views, SQLite migration, Google Calendar and CalDAV sync remain open. Keep using OmaCal for synced calendars.
