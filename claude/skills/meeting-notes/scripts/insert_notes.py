#!/usr/bin/env python3
"""Insert meeting notes under the matching meeting heading in an Obsidian daily note.

Daily notes live at <vault>/<YYYY-MM-DD>.md. Meeting headings look like:

  ## 2026-09-09 19:00 ( #meeting, Core Weekly)

Notes are inserted directly after that heading, before the next "## " heading.
By default the script refuses to touch a section that already has content.

Usage:
  insert_notes.py --vault ~/Desktop/obsidian --date 2026-09-09 --list
  insert_notes.py --vault ~/Desktop/obsidian --date 2026-09-09 \
      --meeting "Core Weekly" --notes notes.md [--append | --replace]

Exit codes: 0 ok, 2 heading not found, 3 section not empty (use --append/--replace).
"""

import argparse
import os
import re
import sys

# Tag is usually #meeting but 1:1s use others, e.g. "( #extracurricular , Matt / Mark)".
HEADING_RE = re.compile(r"^## (\d{4}-\d{2}-\d{2}) (\d{2}:\d{2}) \(\s*(#\w+)\s*,\s*(.+?)\s*\)\s*$")


def meeting_headings(lines):
    found = []
    for i, line in enumerate(lines):
        m = HEADING_RE.match(line)
        if m:
            found.append((i, m.group(2), m.group(4), m.group(3)))
    return found


def section_end(lines, start):
    for j in range(start + 1, len(lines)):
        if lines[j].startswith("## "):
            return j
    return len(lines)


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--vault", required=True)
    p.add_argument("--date", required=True, help="YYYY-MM-DD")
    p.add_argument("--meeting", help="meeting name, case-insensitive substring match")
    p.add_argument("--notes", help="markdown file to insert")
    p.add_argument("--list", action="store_true", help="list meeting headings for the date and exit")
    mode = p.add_mutually_exclusive_group()
    mode.add_argument("--append", action="store_true", help="add after existing section content")
    mode.add_argument("--replace", action="store_true", help="replace existing section content")
    args = p.parse_args()

    path = os.path.join(os.path.expanduser(args.vault), f"{args.date}.md")
    if not os.path.exists(path):
        sys.exit(f"daily note not found: {path}")
    lines = open(path, encoding="utf-8").read().split("\n")
    headings = meeting_headings(lines)

    if args.list:
        for _, time, name, _ in headings:
            print(f"{time}\t{name}")
        return

    if not args.meeting or not args.notes:
        p.error("--meeting and --notes are required unless --list")

    want = args.meeting.lower()
    matches = [h for h in headings if want in h[2].lower()]
    if len(matches) != 1:
        names = ", ".join(f"{t} {n}" for _, t, n, _ in headings) or "none"
        print(f"{'no' if not matches else 'ambiguous'} meeting heading for '{args.meeting}' in {path}. "
              f"headings that day: {names}", file=sys.stderr)
        sys.exit(2)

    start, time, name, tag = matches[0]
    end = section_end(lines, start)
    existing = [l for l in lines[start + 1:end] if l.strip()]

    notes = open(args.notes, encoding="utf-8").read().rstrip("\n").split("\n")

    if existing and not (args.append or args.replace):
        print(f"section '{name}' at {time} already has {len(existing)} lines; "
              f"pass --append or --replace", file=sys.stderr)
        sys.exit(3)

    if args.append:
        body = lines[start + 1:end]
        while body and not body[-1].strip():
            body.pop()
        new = body + notes
    else:
        new = notes

    lines[start + 1:end] = new
    with open(path, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    print(f"wrote {len(notes)} lines under '## {args.date} {time} ( {tag}, {name})' in {path}")


if __name__ == "__main__":
    main()
