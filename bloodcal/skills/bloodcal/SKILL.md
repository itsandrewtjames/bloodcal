---
name: bloodcal
description: Read and manage calendar events, invitations and tasks in BloodCal through its local Linux CLI. Use when the user identifies BloodCal as the calendar to work with.
---

Run `bloodcal --help` for the installed command set. Read `bloodcal agenda --days 7 --json` or `bloodcal events list --from YYYY-MM-DD --to YYYY-MM-DD --json` for occurrences. Ranges are inclusive. Search results can contain a series master. Use a date range to identify the intended occurrence.

Connected rows come from the local cache and can be hidden. A missing event does not establish availability if the calendar is hidden or stale. Use `bloodcal calendars --json` for writable event destinations and `bloodcal tasks lists --json` for task destinations. Creation defaults to local storage. Pass the intended calendar ID with --calendar or task list ID with --list.

Use eventId for local events and sourceId for connected rows. For a local recurrence specify --scope this, following or all according to the request. The first two take --occurrence with the selected startMs. Ask if scope is unclear.

Only submit an RSVP when the user has authorized the response. The command is `bloodcal events respond SOURCE_ID yes|no|maybe`. An unconfirmed write may already have reached the server. Refresh and verify its state before considering a retry. Re-read after changes and report any remaining uncertainty.
