#!/bin/bash

target=$1
current=$(tmux display-message -p '#I')

if [ -z "$target" ]; then
  echo "Usage: tmux-insert-window <target-position>" >&2
  exit 1
fi

# Move current window to temporary position
tmux move-window -s "$current" -t 999

# Get list of window indices (excluding our temp window)
windows=($(tmux list-windows -F '#I' | grep -v '^999$' | sort -rn))

# Shift windows at target position and above up by 1
for win in "${windows[@]}"; do
  if [ "$win" -ge "$target" ]; then
    tmux move-window -s "$win" -t $((win + 1))
  fi
done

# Move our window to target position
tmux move-window -s 999 -t "$target"
