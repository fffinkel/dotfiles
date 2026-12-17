#!/usr/bin/env python3
"""Pull the transcript out of a Gemini meeting-notes Google Doc export.

Input: the raw result of the Google Drive MCP read_file_content call. Either
the JSON envelope ({"fileContent": "..."}) the harness saves for large results,
or the bare markdown text.

Output: a cleaned transcript file (speaker lines, timestamp markers, no bold
markup) plus a one-line JSON header on stdout with the meeting title and date.

Usage:
  extract_transcript.py <input-file> <output-transcript.md>
"""

import json
import re
import sys
from datetime import datetime

MONTHS = {m: i for i, m in enumerate(
    ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"], 1)}


def load(path):
    raw = open(path, encoding="utf-8").read()
    try:
        obj = json.loads(raw)
        if isinstance(obj, dict) and "fileContent" in obj:
            return obj["fileContent"]
    except json.JSONDecodeError:
        pass
    return raw


def find_date(text):
    m = re.search(r"\b([A-Z][a-z]{2})\w* (\d{1,2}), (\d{4})\b", text)
    if not m:
        return None
    mon = MONTHS.get(m.group(1))
    if not mon:
        return None
    return datetime(int(m.group(3)), mon, int(m.group(2))).strftime("%Y-%m-%d")


def find_transcript(text):
    # Gemini tabs render as level-1 headings. The transcript tab heading may
    # carry mojibake emoji, so match on the word only.
    lines = text.splitlines()
    start = None
    for i, line in enumerate(lines):
        if re.match(r"^# .*Transcript", line):
            start = i
            break
    if start is None:
        sys.exit("no '# ... Transcript' heading found; is this a Gemini notes doc?")
    body = lines[start + 1:]
    # Stop at the next level-1 heading, if any.
    for j, line in enumerate(body):
        if re.match(r"^# ", line):
            body = body[:j]
            break
    return body


def find_title(body):
    for line in body:
        m = re.match(r"^## \**(.+?)\**\s*$", line)
        if m:
            return re.sub(r"\s*-\s*Transcript\s*$", "", m.group(1)).strip()
    return None


def clean(body):
    out = []
    for line in body:
        line = line.rstrip()
        if not line.strip():
            continue
        if re.match(r"^## ", line) or re.match(r"^\*+$", line.strip()):
            continue
        if re.match(r"^\s*[A-Z][a-z]{2}\w* \d{1,2}, \d{4}\s*$", line):
            continue
        m = re.match(r"^### \**(\d{2}:\d{2}:\d{2})\**", line)
        if m:
            out.append(f"[{m.group(1)}]")
            continue
        m = re.match(r"^### \**(Transcription ended.*?)\**\s*$", line)
        if m:
            out.append(f"[{m.group(1)}]")
            continue
        if line.startswith("*This editable transcript"):
            continue
        line = re.sub(r"^\*\*(.+?):\*\*\s*", r"\1: ", line)
        out.append(line)
    return "\n".join(out) + "\n"


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    text = load(sys.argv[1])
    body = find_transcript(text)
    title = find_title(body)
    date = find_date("\n".join(body[:10])) or find_date(text)
    transcript = clean(body)
    with open(sys.argv[2], "w", encoding="utf-8") as f:
        f.write(transcript)
    print(json.dumps({
        "title": title,
        "date": date,
        "transcript": sys.argv[2],
        "chars": len(transcript),
    }))


if __name__ == "__main__":
    main()
