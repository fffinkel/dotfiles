---
name: meeting-notes
description: Turn a Gemini meeting-notes Google Doc into a summary plus my action items, written under the matching meeting heading in my Obsidian daily note (~/Desktop/obsidian). Works from the transcript tab, not Gemini's summary. Use only when explicitly invoked via /meeting-notes <google-doc-url>.
disable-model-invocation: true
---

# Meeting notes to Obsidian

`/meeting-notes <google doc url>` fetches the Gemini notes doc, extracts the
transcript, hands it to a cheaper model to summarize, and inserts the result
under the meeting heading in the daily note for that date.

Summarization runs in a subagent on `sonnet`. The main thread only fetches the
doc, runs the two scripts, and relays the result.

## Steps

1. **File ID.** Take the `/d/<id>/` segment from the URL.

2. **Fetch.** Load `mcp__claude_ai_Google_Drive__read_file_content` via
   ToolSearch if it is deferred, then call it with the file ID. Large results
   are saved to a file under `tool-results/` and the result names the path.
   Use that path. Short docs come back inline instead. Then write only the
   transcript tab (from the `# ... Transcript` heading to the end) to
   `<scratchpad>/gdoc.md`; the extractor does not need the other tabs. If
   the tool is unavailable, tell the user to run `/mcp` and authenticate
   "Google Drive", then stop.

3. **Extract transcript.**
   ```
   ~/.claude/skills/meeting-notes/scripts/extract_transcript.py <raw-file> <scratchpad>/transcript.md
   ```
   Prints JSON with `title` and `date`. Both are needed for the next step.

4. **Confirm the heading exists** before spending tokens on summarizing:
   ```
   ~/.claude/skills/meeting-notes/scripts/insert_notes.py --vault ~/Desktop/obsidian --date <date> --list
   ```
   If no heading matches the title, ask the user which heading to use. Do not
   create headings. If the section already has content, show it now and ask
   append or replace while the summary runs. For 1:1s, tell the subagent
   which checkboxes already exist so it does not repeat them, and that
   personal homework counts as an action item.

5. **Summarize.** Spawn one `general-purpose` Agent with `model: "sonnet"`.
   Give it the transcript path, the notes output path
   (`<scratchpad>/notes.md`), and the full text of the "Subagent prompt"
   section below with the placeholders filled. Do not read the transcript in
   the main thread.

6. **Insert.**
   ```
   ~/.claude/skills/meeting-notes/scripts/insert_notes.py --vault ~/Desktop/obsidian \
     --date <date> --meeting "<title>" --notes <scratchpad>/notes.md
   ```
   Exit 3 means the section already has content. Show the user the existing
   lines and ask whether to `--append` or `--replace`.

7. **Report.** Show the action items that were written and the daily note path.
   Keep the summary out of the reply unless asked.

## Subagent prompt

> Read the meeting transcript at `<transcript path>`. Write meeting notes to
> `<notes path>` in exactly this Markdown shape and nothing else:
>
> ```
> - **<Topic>:** <one to three sentences on what was said or decided.>
> - **<Topic>:** ...
> - [ ] <action item for Matt>
> - [ ] <action item for Matt>
> ```
>
> Rules for the summary bullets:
> - One bullet per distinct topic, in meeting order. Usually 4 to 10 bullets.
> - Name who said or decided what. Skip small talk and logistics.
> - Do not include timestamps.
> - Speakers labelled "<Something> - Zoom Room" are a conference room. Use the
>   person's name only when the transcript makes it clear who is talking;
>   otherwise say "someone in the <Something> room".
> - Plain prose. No headers, no nested bullets, no em dashes.
>
> Rules for action items:
> - Matt is Matt Finkel, a staff platform engineer on the Core Application
>   Infrastructure team. His areas: Dependency-Track and CVE policy,
>   platform.toml, Backstage, Claude Code configuration in the monorepo (MCP
>   servers, skills, hooks), app removal tooling, GitHub Actions and CI, ArgoCD.
> - Include an item when Matt was assigned it, when Matt said he would do it,
>   or when it was assigned to "the group" or the core team and falls in his
>   areas. Prefix group items with "(group) ".
> - Exclude items clearly owned by someone else. Exclude items that are only
>   Matt agreeing to keep an eye on something.
> - One line each, imperative, specific enough to act on without the
>   transcript. Include names of PRs, tickets, channels, or tools mentioned.
> - If there are none, write no checkbox lines.
>
> Write the file, then reply with only the checkbox lines you wrote.

## Notes

- Daily note format: `## YYYY-MM-DD HH:MM ( #meeting, <Name>)`. 1:1s use
  other tags, e.g. `( #extracurricular , Matt / Mark)`; the script accepts
  any tag. The vault's carry-over script picks up unchecked `- [ ]` lines
  under that heading, so action items must be checkboxes at the top level
  of the section.
- `insert_notes.py` matches the meeting name case-insensitively as a
  substring and fails if zero or several headings match.
