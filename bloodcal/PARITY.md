# BloodCal and OmaCal 6.20.0

BloodCal can manage a local calendar independently. Keep OmaCal installed for account setup, provider sync and the linked workflows below. This branch does not replace the entire OmaCal application.

| Area | BloodCal today | Remaining differences |
| --- | --- | --- |
| Views | Day and week timelines, month titles, year grid, whole-year ribbon, 90-day list | Different layout, spacing, gestures, zoom and interface scaling |
| Navigation | Shortcut sheet, commands, date and event selection, rolling 3/5/7-day weeks | Incomplete keyboard and touchpad coverage |
| Event editing | Forms, quick entry, all-day events, one-day time ranges, notes, locations, reviewed drag moves | Multi-day and arbitrary time-zone authoring, resizing, guest management and conference creation |
| Recurrence | Four simple frequencies, end dates, single exceptions and whole-series local edits | Advanced rules, this-and-following changes and remote series editing |
| Tasks | Create, edit, complete and reopen local tasks. Show and toggle supported linked tasks | Independent task-list sync, undated local tasks and full recurring task semantics |
| Search | Year search with location filters, command-line queries and recurring result grouping | Full multi-year indexed search and advanced filters |
| Accounts | Optional access to calendar colors, events and tasks through OmaCal | Independent Google OAuth, CalDAV and iCloud clients, keyring, offline write queue, and conflict resolution |
| Invitations | Guest details, HTTPS meeting links and confirmation for supported individual responses | Persistent invitation inbox, guest notifications, decline and reschedule tracking |
| Reminders | Desktop notifications, quiet title filter and duplicate suppression while open | Closed-window service, snooze, missed reminders and provider alarm rules |
| Calendar files | Local iCalendar transfer and manually refreshed read-only HTTPS feeds | Full RFC 5545, time-zone definitions, shared subscriptions and recurrence exceptions in third-party clients |
| Desktop | Linux application entry, theme refresh, GPU acceleration, CLI, preferences and cached linked weather | Tray, login startup, bar plugin, background updates, per-day forecast, macOS builds and signed packages |

## Verification boundaries

The native UI was exercised with isolated data. Checks included quick creation, saving, search, moving a calendar item with the pointer, completing a task, switching views and opening a linked event. The connected profile used an extracted copy of OmaCal and synthetic SQLite records. No live account writes, invitations or replies were sent. Provider-side behavior and timing remain unverified. Linked calls run synchronously. A slow provider or CLI can delay the window.

BloodCal reads linked civil dates from the CLI. Check all-day events from calendars in other time zones in OmaCal. Desktop reminders require the application to be running during the due minute. A local edit that conflicts with another process requires a reload. The linked preflight checks reduce stale writes, but the provider can still change between the check and submission.
