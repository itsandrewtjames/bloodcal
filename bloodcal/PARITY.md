# OmaCal 6.20.0 feature coverage

BloodCal runs independently on Linux. **Full parity remains open.** This checklist distinguishes software implemented here from workflows verified with a live provider. The previous hybrid branch remains available for reference.

| Area | Working in this branch | Remaining differences or checks |
| --- | --- | --- |
| Calendar | Day, week, month, year, big year, 90-day list, search, command palette, quick entry and drag preview | Resize handles, gesture and zoom behavior, custom week starts and a second time zone |
| Events | Multi-day spans, local exceptions, daily, weekday, weekly, monthly and yearly patterns, intervals, selected weekdays, counts and end dates | Full recurrence grammar and time-zone editing |
| Series changes | Local single, following and entire series edits, Google instance edits | Google series splitting, edits to complex or recurring DAV objects |
| Tasks | Local tasks, completion, timed and date-only entries, CalDAV VTODO and writable list destinations | Multiple named local lists, undated local tasks and automatic advancement of remote repeating tasks |
| Google | Desktop OAuth with PKCE, selected calendars, paging, offline cache, conditional writes, guests, Meet creation and replies | Requires a desktop client JSON. Sync covers roughly one year back and two ahead. Live consent, invitations, conference creation and writes still need verification |
| DAV | One CalDAV or iCloud account, discovery, sync, conditional event and task writes, IANA time conversion | Multiple DAV accounts, server-specific scheduling, real iCloud and production DAV interoperability |
| Invitations | Unanswered Google count and inbox, attendee details, meeting links and confirmation before responding | Change history, reschedules, cancellations, decline tracking, persistent invitation notifications and background replies |
| Files and feeds | Local ICS import and export, read-only HTTPS WebCal, UTC and named zones on simple items | Unsupported rules, custom zones and files combining zoned dates with recurrence can be rejected. Check a feed before relying on it |
| Reminders | Local notifications while open, optional user timer, five-minute catch-up, retry and duplicate suppression | Snoozing, provider alarms and longer offline recovery |
| Sync | Cached reads, explicit sync, optional timer and stale revision checks | A durable offline write queue, automatic conflict resolution and nonblocking sync in the window |
| Desktop | EGL/GLES, themes, tray, optional Omarchy upcoming events widget, cached weather in Celsius | Widget task list and full popup, weather settings, macOS, update distribution and package integration |
| CLI | Opt-in Codex skill, local JSON commands, provider IDs for writes, RSVP, tasks and feed management | Original command and JSON compatibility, automatic agent skill installation across multiple tools and migration from existing databases |

## Evidence

- The native build runs the Blood test suite. The command suites exercise stable identifiers, recurrence splitting, corrupted storage, transfer and cache preservation.
- The Google suite uses a real loopback callback with a test browser, keyring and HTTP responses. It checks successful and failed sync, write notification parameters, responses and logout. It sends nothing to Google.
- The DAV suite uses a local HTTP server to test authentication, discovery, timezone conversion, task completion and conditional writes. It exercises the compiled CLI and rejects a stale delete.
- The isolated desktop suite checks the native window and tray with failing substitutes for the old engine and OmaCal. It does not exercise every control.
- The [M1 Max measurements](PROFILE.md) cover a local month calendar. They exclude active accounts, tray, widget, reminders running in a separate process and background sync.
