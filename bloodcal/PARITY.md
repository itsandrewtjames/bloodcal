# BloodCal feature coverage compared with OmaCal 6.20.0

**Full parity remains open.** This Linux build runs without an OmaCal installation. The previous hybrid branch is preserved separately. Calendar and account code is Blood. The existing C graphics and tray bindings, shaders, shell launcher, system utilities and optional QML bar widget are still part of the distribution.

| Area | Implemented in BloodCal | Remaining differences and verification |
| --- | --- | --- |
| Calendar | Five views, 90-day list, search, command palette, quick entry, drag preview, timed resize, timeline zoom, swipe on the date heading, configurable week starts and a second clock | Trackpad and gesture coverage, exact layout and keyboard behavior, zoom outside Day and Week. The second clock uses the selected date across the week |
| Events | Multi-day spans, local exceptions, daily, weekday, weekly, monthly and yearly patterns, intervals, selected weekdays, counts, end dates and single-event time-zone conversion | Full recurrence grammar and a persistent per-event source zone. Converted entries use local wall time |
| Series changes | Local single, following and entire series changes, Google instance edits | Google series splitting and complex recurring DAV changes |
| Tasks | Named local lists, undated, timed, date-only and recurring local tasks with completion history. CalDAV VTODO and writable list destinations. Completion advances simple recurring DAV tasks using one conditional write | DAV advancement excludes exceptions and BYDAY and leaves no separate remote archive for previous occurrences. Advanced priority and scheduling behavior remain incomplete |
| Google | Desktop OAuth with PKCE, selected calendars, paging, offline cache, conditional writes, guests, Meet creation and responses | Requires a desktop client JSON. Sync covers roughly one year back and two ahead. Live consent, invitations, conference creation and writes need provider verification |
| DAV | Multiple CalDAV and iCloud accounts, legacy single-account cache loading, discovery, sync, conditional event and task writes, IANA time conversion | Server-specific scheduling, account management, real iCloud and production DAV interoperability |
| Invitations | Unanswered Google inbox, attendee details, meeting links, change history, reschedule and cancellation records, guest declines, dismissals, desktop notices and queued replies | Provider-specific edge cases and validation of real delivery, reschedules and attendee status |
| Files and feeds | Local ICS import and export, read-only HTTPS WebCal, display alarms and mixed files with finite zoned series. Where daylight saving shifts an occurrence, import may create separate entries | Zoned recurrence requires a UID and a bounded series within 4,096 occurrences and about 100 years. Custom zone definitions, advanced exceptions and unsupported rules can reject a file |
| Reminders | Notifications while open, optional user timer, five-minute catch-up, retry, duplicate suppression, persistent snoozing, Omarchy join, open and snooze buttons, Google popup leads and relative DAV display alarms | Multiple simultaneous alarm definitions, extended offline recovery and full alarm action support |
| Sync | Cached reads, background manual refresh, optional timer, per-calendar visibility and a persistent queue for connected creates, edits and RSVPs | A failed refresh delays the queue. Unconfirmed submissions stop for review. No automatic conflict merging or queued deletes. Direct saves can still block |
| Desktop | EGL/GLES, themes, tray, optional Omarchy upcoming events widget, cached weather with Celsius and Fahrenheit | Full widget popup and task list, macOS, updater, distribution packaging |
| CLI and migration | Opt-in Codex skill, local JSON commands, provider IDs, RSVP, tasks, feeds, outbox and a read-only importer for supported on-device database records | Exact command and JSON compatibility, multi-agent setup and full database transfer. The importer rejects unsupported data such as timed recurrences and guest-bearing events. It does not import credentials |

## Evidence

- The integrated Linux build runs Blood tests. Executable suites cover the CLI, calendar commands, transfer, reminders, Google, DAV, migration, desktop, meeting shortcuts and Omarchy notification actions.
- Google tests use a real local callback with simulated browser, keyring, notifications and HTTP endpoints. The queue test loses a response after submission and verifies that the next sync does not submit a duplicate.
- DAV tests exercise a local HTTP server, separate accounts, migration, time zones, completion and stale writes. The migration suite uses a synthetic SQLite database.
- The desktop suite blocks the old engine and OmaCal. It opens the native window and tray, creates an event and opens another panel while a delayed feed is still syncing. The suite does not cover every control.
- The [M1 Max profile](PROFILE.md) measures a local month calendar. It excludes active accounts, optional tray, widget and background sync.
