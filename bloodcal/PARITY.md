# Standalone BloodCal compared with OmaCal 6.20.0

The Linux installation includes a native Blood window and a Full Calendar window built from the fork's Rust, Tauri and Svelte sources. The latter supplies the provider clients, sync loop, database, desktop services and original calendar interactions. Neither window invokes an installed OmaCal. Full Calendar opens with `bloodcal full` or **G**, then **Enter**. In the native window **G**, then **C** toggles connected data.

| Workflow | Native Blood window | Full Calendar |
| --- | --- | --- |
| Calendar views | Day, week, month, year, big year, upcoming list | Original views, keyboard navigation, gestures, scaling and zoom |
| Event editing | Quick entry, single-day forms, drag moves, limited connected edits | Multi-day and time-zone editing, resizing, guests, conferences and original recurrence scopes |
| Recurrence | Four frequencies, end dates, exceptions and whole-series local changes | Original series editor and provider-specific recurrence behavior |
| Tasks | Dated local tasks and linked task completion | On-device lists and CalDAV tasks, including undated tasks |
| Search | Selected year, location and CLI filters | Original search across synced data |
| Accounts | Shows connected data and offers connected destinations | Google, iCloud, CalDAV, WebCal, system keyring and sync |
| Invitations | Guest details, meeting links and confirmed single replies | Invitations, changed meetings, declines and guest notifications |
| Reminders | Local notifications while open | Account notifications, snooze, tray and login startup |
| Files | Limited local iCalendar import and export, manual HTTPS feed refresh | Original calendar import, export and subscriptions |
| Desktop | Vulkan renderer and local CLI | Full CLI, weather, themes, tray and optional Omarchy widget |

## Differences and limits

- Local Blood JSON items and Full Calendar's database are separate. Connecting shows the engine's items in the native window. A local JSON event is never silently copied to a provider. The native editor intentionally limits remote modifications. Use Full Calendar for advanced operations.
- The full feature set uses a second executable and a WebKit process tree. The earlier native-only [benchmark](PROFILE.md) does not include them.
- The standalone build has its own application ID, data, IPC, keyring service, Google credentials and agent skill. Existing OmaCal sessions are not reused. Source builds require a Google desktop OAuth client for Google sign-in. See the [setup instructions](README.md).
- The Omarchy widget is installed by explicit request. The upstream release checker and self-updater are disabled so an OmaCal release cannot replace BloodCal. Rebuild and reinstall to update. This branch provides a Linux installer. Signed release bundles and macOS support are outside the verified build.

## Evidence

Run `./build-engine --test` after building to exercise the shared Rust libraries and standalone configuration. The [desktop test](test-standalone) installs into a temporary prefix, uses private Wayland and D-Bus sessions, and puts a failing omacal command on PATH. It checks the credential importer, agent skill isolation, independent database, native connection preference, engine launch, a synthetic event, and task creation through the running engine's IPC socket. The installed files run outside the source tree.

The feature table identifies the implementation available in each window. It is not a claim of exhaustive end-to-end parity. Live provider sign-in, account writes, invitations, login startup, desktop notifications and widget installation have not been exercised on a real account or desktop.
