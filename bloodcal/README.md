# BloodCal for Linux

BloodCal runs independently of OmaCal. Blood handles the calendar, editor, accounts, storage, CLI and tray actions. The window uses the Blood UI library with a [C graphics host](graphics/native.c) and GLSL shaders for EGL and OpenGL ES. The tray binds to GTK through a small C callback. The optional Omarchy widget uses QML.

[Feature coverage](PARITY.md) · [M1 Max measurements](PROFILE.md)

## Build and install

Use Blood 0.0.19, Clang with C23 support, Wayland, xkbcommon, XCB and RandR, EGL, OpenGL ES, HarfBuzz, Fontconfig and FreeType. Building the tray also requires GTK 3 and Ayatana AppIndicator. Run these commands from the bloodcal directory.

```sh
./build-linux
./build-tray
./install-linux
bloodcal
```

The build runs Blood checks and tests in a temporary copy of the locked UI packages with the native renderer configured. The installer puts the launcher in ~/.local/bin, the executables in ~/.local/lib/bloodcal and the desktop entry in ~/.local/share/applications. For software rendering set BLOODCAL_RENDERER=software. Set BLOODCAL_GRAPHICS_DEBUG=1 to see the selected GPU.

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
| Connections, show or hide accounts, sync | G, then C or Enter |
| Commands or settings | Ctrl+K or comma |
| Help, refresh, or fullscreen | F1, F5, F11 |

Press Q and type `Team lunch tomorrow at 12pm`. Review the proposed event and save it. Drag a calendar item to preview a change before saving. For a repeating local item, open it to choose one occurrence, this and following occurrences, or the entire series.

Use **I** for unanswered invitations. Search includes cached entries beyond the current year. Settings control the startup view, week length, duplicate meetings, completed tasks and reminders.

## Local calendar and tasks

```sh
bloodcal events create --title Review --date 2027-01-04 --start 09:00 --end 10:00 --repeat weekly --days MO,WE --count 6 --reminder 15
bloodcal events list --from 2027-01-01 --to 2027-01-31 --json
bloodcal tasks add "Prepare notes" --due 2027-01-04
bloodcal agenda --days 7 --json
bloodcal search "location: office" --json
bloodcal export > calendar.ics
bloodcal import calendar.ics
bloodcal --help
```

Local storage lives in $XDG_DATA_HOME/bloodcal or ~/.local/share/bloodcal. Back up that directory before making bulk changes. Local event IDs persist across deletions. For a recurring local event, use --scope this or --scope following together with --occurrence and the startMs from the listing. Use --scope all for a whole series.

## Connect calendars

Provider requests use curl. For Google, enable Calendar API on your own desktop OAuth client and download the client JSON. Login uses xdg-open and a loopback callback. For iCloud use an app-specific password. The DAV commands read the password on standard input. These examples use systemd-ask-password to keep it out of shell history.

```sh
bloodcal google setup /path/to/client.json
bloodcal google login
bloodcal google accounts
systemd-ask-password "iCloud password" | bloodcal dav setup icloud me@example.com
systemd-ask-password "CalDAV password" | bloodcal dav setup caldav https://calendar.example.org/ me
bloodcal subscribe Team https://calendar.example.org/team.ics
bloodcal sync
bloodcal calendars --json
bloodcal tasks lists --json
```

Choose one DAV account. Press **G** then **C** to include connected data. Hiding it leaves credentials intact. Use --calendar with a writable calendar ID for events or --list with a DAV list ID for tasks. Use the current sourceId for connected updates and responses. If the provider cannot confirm a write, sync and inspect the result before retrying.

**Credential storage** uses secret-tool with Secret Service when available. The fallback stores secrets as plaintext in owner-only files. The event cache also contains private data.

## Optional desktop features

Run `bloodcal skill install` to link the packaged Codex skill under $CODEX_HOME/skills or ~/.codex/skills. Reinstalling the app refreshes the linked instructions. An existing unrelated skill is preserved.

Run bloodcal tray for the menu. The window checks reminders every 30 seconds using notify-send. The optional systemd user units check reminders every minute and sync every ten minutes. They assume the default install location. To enable them, run

```sh
systemctl --user daemon-reload
systemctl --user enable --now bloodcal-remind.timer bloodcal-sync.timer bloodcal-tray.service
```

Run ./install-widget --enable to add the Omarchy bar widget. It reads bloodcal widget upcoming from the cache. To fetch a forecast, run bloodcal weather LATITUDE LONGITUDE. This sends those coordinates to Open-Meteo. The Weather button reads the cached forecast.

## Verification

After building both executables, run the following from this directory.

```sh
set -e
for test in test-cli test-commands test-transfer test-reminders test-google test-dav test-desktop
do
    ./"$test"
done
```

The suites use temporary profiles, mocked Google services and a loopback DAV server. The desktop test requires Sway, D-Bus, Python with dbus and GI bindings, grim, wtype, ImageMagick and Tesseract.
