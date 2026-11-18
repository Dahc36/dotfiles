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

select_session_tab() {
  local session_client_ttys
  session_client_ttys=$(tmux list-clients -t "$1" -F '#{client_tty}')
  osascript - "$session_client_ttys" <<'APPLESCRIPT'
on run {sessionClientTtys}
  tell application "iTerm2"
    activate
    repeat with aWindow in windows
      repeat with aTab in tabs of aWindow
        repeat with aSession in sessions of aTab
          if tty of aSession is in paragraphs of sessionClientTtys then
            select aWindow
            select aTab
            return
          end if
        end repeat
      end repeat
    end repeat
  end tell
end run
APPLESCRIPT
}

go_to_session() {
  local pane="$1"
  select_session_tab "$pane"
  tmux select-window -t "$pane"
  tmux select-pane -t "$pane"
}

command_going_to_session() {
  printf '%q ' env "PATH=$PATH" "TMUX=$TMUX" bash "$(realpath "$0")" go-to-session "$TMUX_PANE"
}

report_broken_ping() {
  local problem="$1" fix="$2"
  osascript - "$problem" "$fix" <<'APPLESCRIPT'
on run {problem, fix}
  display notification fix with title "The ping is broken" subtitle problem
end run
APPLESCRIPT
}

ping() {
  if session_is_on_screen; then return; fi

  if ! command -v terminal-notifier > /dev/null; then
    report_broken_ping "terminal-notifier is missing" "Run: brew install terminal-notifier"
    return 1
  fi

  local input session_id directory reason
  input=$(cat)
  session_id=$(jq -r '.session_id' <<< "$input")
  directory=$(jq -r '.cwd' <<< "$input")
  reason=$(jq -r '.message' <<< "$input")

  local project_root branch
  project_root=$(git -C "$directory" rev-parse --show-toplevel 2> /dev/null || echo "$directory")
  branch=$(git -C "$directory" branch --show-current 2> /dev/null || true)

  local banner=(-title "${project_root##*/}" -message "$reason" -sound default -group "$session_id")
  if [[ -n "$branch" ]]; then banner+=(-subtitle "$branch"); fi
  if [[ -n "${TMUX_PANE:-}" ]]; then banner+=(-execute "$(command_going_to_session)"); fi

  local notifications_not_allowed=3 notifier_status=0
  terminal-notifier "${banner[@]}" || notifier_status=$?
  if (( notifier_status == notifications_not_allowed )); then
    report_broken_ping "macOS has not allowed terminal-notifier" "Allow it in System Settings > Notifications"
  fi
  return "$notifier_status"
}

case "${1:-}" in
  go-to-session) go_to_session "$2" ;;
  *) ping ;;
esac
