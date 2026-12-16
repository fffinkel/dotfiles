#!/bin/sh
# SessionEnd hook: in folders named mattf.*, save the session ID for resuming.
input=$(cat)
cwd=$(printf '%s' "$input" | jq -r '.cwd')
id=$(printf '%s' "$input" | jq -r '.session_id')
case "$(basename "$cwd")" in
  mattf.*) printf '%s\n' "$id" > "$cwd/.claude.resume.txt" ;;
esac
exit 0
