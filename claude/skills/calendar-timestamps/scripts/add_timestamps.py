#!/usr/bin/env python3
"""Add meeting headings to today's Obsidian daily note from Google Calendar events.

Input: a JSON file holding a list of Google Calendar events (the `items` array
of an events.list response, or the bare list). Each event needs `summary` and
`start.dateTime`; `attendees` and `organizer` decide whether it counts as
accepted.

An event is used when:
  - it has a start time (all-day events are skipped), and
  - the attendee with `self: true` has `responseStatus: "accepted"`, or the
    event has no attendees and `organizer.self` is true.

A heading is added as `## YYYY-MM-DD HH:MM ( #meeting, <summary>)`, placed in
time order among the existing `## YYYY-MM-DD HH:MM` headings. Events are skipped
when the note already has a meeting heading with the same name (case-insensitive)
or the same start time.

Usage:
  add_timestamps.py --vault ~/Desktop/obsidian --events events.json [--date YYYY-MM-DD] [--dry-run]

Exit codes: 0 ok, 1 daily note missing or bad input.
"""

import argparse
import json
import os
import re
import sys
from datetime import date, datetime

TIME_HEADING_RE = re.compile(r"^## (\d{4}-\d{2}-\d{2}) (\d{2}:\d{2}) \((.*)\)\s*$")
MEETING_TAG_RE = re.compile(r"^\s*#\w+\s*,\s*(.+?)\s*$")


def load_events(path):
    data = json.load(open(path, encoding="utf-8"))
    if isinstance(data, dict):
        data = data.get("items", data.get("events", []))
    if not isinstance(data, list):
        sys.exit("events file must be a list or an object with an items key")
    return data


def accepted(event):
    attendees = event.get("attendees") or []
    if attendees:
        return any(a.get("self") and a.get("responseStatus") == "accepted" for a in attendees)
    return bool((event.get("organizer") or {}).get("self"))


def local_start(event):
    raw = (event.get("start") or {}).get("dateTime")
    if not raw:
        return None
    return datetime.fromisoformat(raw.replace("Z", "+00:00")).astimezone()


def existing_meetings(lines):
    """Return (index, time, name or None) for every timestamp heading."""
    out = []
    for i, line in enumerate(lines):
        m = TIME_HEADING_RE.match(line)
        if not m:
            continue
        tag = MEETING_TAG_RE.match(m.group(3))
        out.append((i, m.group(2), tag.group(1) if tag else None))
    return out


def insert_index(lines, headings, time):
    for i, t, _ in headings:
        if t > time:
            return i
    return len(lines)


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--vault", required=True)
    p.add_argument("--events", required=True, help="JSON file of Google Calendar events")
    p.add_argument("--date", default=date.today().isoformat(), help="YYYY-MM-DD, default today")
    p.add_argument("--dry-run", action="store_true", help="print changes without writing")
    args = p.parse_args()

    path = os.path.join(os.path.expanduser(args.vault), f"{args.date}.md")
    if not os.path.exists(path):
        sys.exit(f"daily note not found: {path}")
    text = open(path, encoding="utf-8").read()
    lines = text.split("\n")

    meetings = []
    for ev in load_events(args.events):
        title = (ev.get("summary") or "").strip()
        start = local_start(ev)
        if not title or start is None:
            continue
        if start.date().isoformat() != args.date:
            continue
        if ev.get("status") == "cancelled" or not accepted(ev):
            print(f"skip  {start:%H:%M}  {title}  (not accepted)")
            continue
        meetings.append((start.strftime("%H:%M"), title))

    added = 0
    for time, title in sorted(meetings):
        headings = existing_meetings(lines)
        names = {n.lower() for _, _, n in headings if n}
        times = {t for _, t, n in headings if n}
        if title.lower() in names or time in times:
            print(f"skip  {time}  {title}  (already in note)")
            continue
        heading = f"## {args.date} {time} ( #meeting, {title})"
        idx = insert_index(lines, headings, time)
        if idx == len(lines):
            while lines and not lines[-1].strip():
                lines.pop()
            lines.append(heading)
            lines.append("")
        else:
            lines.insert(idx, heading)
        print(f"add   {time}  {title}")
        added += 1

    if added and not args.dry_run:
        with open(path, "w", encoding="utf-8") as f:
            f.write("\n".join(lines))
    print(f"{'would add' if args.dry_run else 'added'} {added} heading(s) to {path}")


if __name__ == "__main__":
    main()
