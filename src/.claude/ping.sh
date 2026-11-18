#!/bin/bash

set -euo pipefail

iterm_is_frontmost() {
  local iterm_bundle_id="com.googlecode.iterm2" frontmost_app
  frontmost_app=$(lsappinfo info -only bundleid "$(lsappinfo front)")
  [[ "$frontmost_app" == *"\"$iterm_bundle_id\"" ]]
}

pane_is_in_view() {
  local in_current_window_and_not_hidden_by_a_zoom='#{&&:#{window_active},#{||:#{pane_active},#{==:#{window_zoomed_flag},0}}}'
  [[ $(tmux display-message -p -t "$TMUX_PANE" "$in_current_window_and_not_hidden_by_a_zoom") == 1 ]]
}

session_tab_is_current() {
  local current_tab_tty
  current_tab_tty=$(osascript -e 'tell application "iTerm2" to tty of current session of current tab of current window')
  tmux list-clients -t "$TMUX_PANE" -F '#{client_tty}' | grep -qx "$current_tab_tty"
}

session_is_on_screen() {
  [[ -n "${TMUX_PANE:-}" ]] && iterm_is_frontmost && pane_is_in_view && session_tab_is_current
}

if session_is_on_screen; then exit 0; fi

input=$(cat)
session_id=$(jq -r '.session_id' <<< "$input")
directory=$(jq -r '.cwd' <<< "$input")
reason=$(jq -r '.message' <<< "$input")

project_root=$(git -C "$directory" rev-parse --show-toplevel 2> /dev/null || echo "$directory")
branch=$(git -C "$directory" branch --show-current 2> /dev/null || true)

banner=(-title "${project_root##*/}" -message "$reason" -sound default -group "$session_id")
if [[ -n "$branch" ]]; then banner+=(-subtitle "$branch"); fi

terminal-notifier "${banner[@]}"
