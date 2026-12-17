---
name: calendar-timestamps
description: Add a "## YYYY-MM-DD HH:MM ( #meeting, <Name>)" heading to today's Obsidian daily note (~/Desktop/obsidian) for every Google Calendar meeting I have accepted today. Skips meetings already in the note. Today only. Use only when explicitly invoked via /calendar-timestamps.
disable-model-invocation: true
---

# Calendar timestamps to Obsidian

`/calendar-timestamps` reads today's Google Calendar events, keeps the ones I
accepted, and inserts a meeting heading for each into today's daily note in
time order. Headings that already exist (same name or same start time) are
left alone. No other day is touched.

## Steps

1. **Fetch today's events.** Load the Google Calendar MCP tool via ToolSearch
   (search "calendar events list") and call it for the primary calendar with
   `timeMin` = today 00:00 local and `timeMax` = today 23:59 local,
   `singleEvents: true`. Ask for full event objects; the script needs
   `summary`, `start.dateTime`, `attendees[].self`,
   `attendees[].responseStatus`, and `organizer.self`. If the tool is
   unavailable, tell the user to run `/mcp` and connect "Google Calendar",
   then stop.

2. **Save the raw result** to `<scratchpad>/events.json`. Either the events
   list or the whole response object with an `items` key is fine. Do not
   filter or reshape events by hand; the script decides what counts as
   accepted.

3. **Preview.**
   ```
   ~/.claude/skills/calendar-timestamps/scripts/add_timestamps.py --vault ~/Desktop/obsidian \
     --events <scratchpad>/events.json --dry-run
   ```
   Fails if today's daily note does not exist. Tell the user to create the
   note first; do not create it.

4. **Write.** Rerun without `--dry-run`.

5. **Report.** List the headings added and the ones skipped as already
   present. One line each.

## Notes

- Accepted means: my attendee entry has `responseStatus: accepted`, or the
  event has no attendees and I am the organizer. Tentative, declined,
  unanswered, cancelled, and all-day events are skipped.
- Times are written in the machine's local timezone, matching how the
  Obsidian timestamp template writes them.
- The script never edits existing headings or section content, only inserts
  new heading lines.
- `/meeting-notes` fills in the section under a heading afterwards.
