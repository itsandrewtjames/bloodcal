# BloodCal for Linux

BloodCal runs independently of OmaCal. Blood handles the calendar, editor, accounts, storage, CLI and tray actions. The window uses the Blood UI library with a [C graphics host](graphics/native.c) and GLSL shaders for EGL and OpenGL ES. The tray binds to GTK through a small C callback. The Omarchy widget uses QML.

[Feature coverage](PARITY.md) · [M1 Max measurements](PROFILE.md)

## Build and install

Use Blood 0.0.19, Clang with C23 support, Wayland, xkbcommon, XCB and RandR, EGL, OpenGL ES, HarfBuzz, Fontconfig and FreeType. Building the tray also requires GTK 3 and Ayatana AppIndicator. Run these commands from the bloodcal directory.

```sh
blood pkg fetch
./build-linux
./build-tray
./install-linux
bloodcal
```

The build runs Blood checks and tests in a temporary copy of the locked UI packages with the native renderer configured. The installer puts the launcher in ~/.local/bin, the executables in ~/.local/lib/bloodcal and the desktop entry in ~/.local/share/applications. For software rendering set BLOODCAL_RENDERER=software. Set BLOODCAL_GRAPHICS_DEBUG=1 to see the selected GPU.

On Omarchy, `./install-icon` installs the Papercraft template for the launcher and tray. Omarchy redraws the icon when the palette changes. Other desktops can use the static SVG in the user pixmaps directory.

## Open your calendar

Run `./run-linux` after building. If you installed the launcher, run `bloodcal`.

The calendar stays visible behind dialogs. Press Escape to go back. Click outside the shortcut guide or event details to dismiss them. Clicking outside an event editor keeps the draft open.

| Action | Keys |
| --- | --- |
| Day, week, month, year, big year | 1 to 5 |
| Previous or next period | H or L, Page Up or Page Down |
| Previous or next day | B or W, left or right arrow |
| Previous or next event | K or J |
| Open the selected meeting link from the calendar or event details | Shift+J |
| Today | T or Home |
| Create or quick create | N or Q |
| Open, save, or go back | Enter, Ctrl+Enter, Esc |
| Search, list upcoming events, or manage tasks | /, F, X |
| Connections, show or hide accounts, sync | G, then C or Enter |
| Review or snooze reminders | R |
| Zoom the day and week timeline | Ctrl+= or Ctrl+− |
| Show or hide the agenda sidebar | S |
| Commands or settings | Ctrl+K or comma |
| Help, refresh, or fullscreen | F1, F5, F11 |

Press Q and type `Team lunch tomorrow at 12pm`. Review the proposed event and save it. Drag a calendar item to preview a change before saving. For a repeating local item, open it to choose one occurrence, this and following occurrences, or the entire series.

Use **I** for unanswered invitations and **G** for meeting updates. Search includes cached entries beyond the current year. Settings control the startup view, first weekday, week length, timeline scale, second time zone, temperature units, duplicate meetings, completed tasks and reminders.

The agenda opens alongside Day, Week and Month on wide displays. Close it with **×** and bring it back with **Show agenda** or **S**. BloodCal remembers your choice. Use **Menu → Calendar connections** or **G** to manage sources.

Drag left or right across the date heading to change periods. In Day and Week, drag the bottom edge of a single-day timed event to preview a new end time in 15-minute increments. The handle appears on editable blocks at least 24 points high.

Enter an IANA name such as `Asia/Tokyo` in the editor to convert a single timed entry to local time. Review the converted date and times before saving. A second clock in Day and Week shows the other zone for the selected date. The calendar stores the converted wall time.

## Local calendar and tasks

```sh
bloodcal events create --title Review --date 2027-01-04 --start 09:00 --end 10:00 --repeat weekly --days MO,WE --count 6 --reminder 15
bloodcal events list --from 2027-01-01 --to 2027-01-31 --json
bloodcal events create --title Call --date 2027-01-05 --start 09:00 --end 09:30 --zone Asia/Tokyo
bloodcal tasks list-create Research
bloodcal tasks lists --json
bloodcal tasks add "Prepare notes"
bloodcal tasks add "Weekly review" --due 2027-01-04 --repeat weekly --count 4
bloodcal agenda --days 7 --json
bloodcal search "location: office" --json
bloodcal export > calendar.ics
bloodcal import calendar.ics
bloodcal --help
```

Local storage lives in $XDG_DATA_HOME/bloodcal or ~/.local/share/bloodcal. Back up that directory before making bulk changes. Local event IDs persist across deletions. For a recurring local event, use --scope this or --scope following together with --occurrence and the startMs from the listing. Use --scope all for a whole series.

Use `--list ID` to select a task list. Omitting the due date creates an undated local task. Completing a repeating local task advances it under its existing ID and keeps a separate completed occurrence. Deleting a local list moves its tasks into Local tasks.

### Import an existing local database

`bloodcal migrate omacal /absolute/path/to/omacal.db` uses the sqlite3 command in read-only mode. It imports supported on-device rows and lists. It skips previously imported identifiers, leaves the source alone and rejects unsupported records before saving. Connected accounts and credentials require separate setup. Supported inputs and limitations are listed in [PARITY.md](PARITY.md).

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

Repeat setup for each DAV account. Use `bloodcal dav status` to list the accounts and calendars. Press **G** then **C** to include connected data. Hiding it leaves credentials intact. Use --calendar with a writable calendar ID for events or --list with a DAV list ID for tasks. Use the current sourceId for connected updates and responses. If the provider cannot confirm a write, sync and inspect the result before retrying.

### Pending changes

Choose **Save on next sync** for a connected create or edit with guest notifications off. Confirmed Google responses also enter this queue and trigger background sync. **G → Pending changes** shows the queue and lets you remove individual entries. Removal cannot undo a request already submitted to a server.

The sync process refreshes the accounts before submitting pending writes. A failed refresh leaves queued changes untouched. If a write may have reached the server, BloodCal marks it for review and skips it on subsequent syncs. Check the provider before resubmitting. Use `bloodcal outbox` to inspect queued changes, including event details. Use `bloodcal outbox remove ID` to drop an entry.

**Credential storage** uses secret-tool with Secret Service when available. The fallback stores secrets as plaintext in owner-only files. The event cache also contains private data.

## Optional desktop features

Run `bloodcal skill install` to link the packaged Codex skill under $CODEX_HOME/skills or ~/.codex/skills. Reinstalling the app refreshes the linked instructions. An existing unrelated skill is preserved.

The window checks reminders every 30 seconds. On Omarchy, reminder cards offer **Open event** and **Snooze 5m**. **Join meeting** appears first when the event has a supported HTTPS meeting link. Clicking the card runs its first action. Opening a reminder launches a separate BloodCal window for that occurrence. Snoozing affects only that occurrence.

Actions work for recent reminders (up to 24 hours). BloodCal looks up meeting links in the current calendar cache when you click. If Omarchy’s notification helper is unavailable, BloodCal falls back to `notify-send` without the buttons.

Press **R** to snooze a recent reminder for 5, 15 or 60 minutes, or cancel a snooze. Use `bloodcal snooze local:ID MINUTES` for a local item. Running manual sync from the window requires setsid from util-linux. The optional systemd user units check reminders every minute and sync every ten minutes. They assume the default install location. To enable them, run

```sh
systemctl --user daemon-reload
systemctl --user enable --now bloodcal-remind.timer bloodcal-sync.timer bloodcal-tray.service
```

### Omarchy mini agenda

The default Linux install adds the calendar button when the Omarchy shell is running. To install or update the button separately, run `./install-widget --enable` in an active session. The tray service skips startup when the widget is installed. Other Linux desktops can use `bloodcal tray` for a standalone menu.

- Left-click for the next seven days. Switch between **Agenda** and **Tasks**, and use **Earlier today** to reveal finished events.
- **Join** opens a meeting link. **Open calendar** or middle-click brings up the full window.
- Right-click for **Quick create**, **Sync now** and **Settings**.
- Press **Escape** or click outside to dismiss.

The widget reads `bloodcal widget upcoming` when opened and every minute while visible. Its JSON can contain private titles and meeting links. Tasks show incomplete items due in the seven-day window.

To fetch a forecast, run `bloodcal weather LATITUDE LONGITUDE`. This sends those coordinates to Open-Meteo. Day and Week show cached highs next to each date. Click a temperature to see the forecast for that date. The agenda also has a Weather button for the selected day.

## Verification

After building both executables, run the following from this directory.

```sh
set -e
for test in test-cli test-commands test-transfer test-reminders test-google test-dav test-migrate test-desktop test-join
do
    ./"$test"
done
```

The suites use temporary profiles, mocked Google services and a loopback DAV server. The desktop test requires Sway, D-Bus, Python with dbus and GI bindings, grim, wtype, ImageMagick and Tesseract.

On Omarchy, run `./test-notification-actions` to verify the action payloads, event window, meeting launch and snooze. It intercepts the D-Bus send and browser launch in a temporary profile.
