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

in_tmux() {
  [[ -n "${TMUX_PANE:-}" ]]
}

tmux_client_ttys() {
  local pane="$1"
  tmux list-clients -t "$pane" -F '#{client_tty}'
}

tmux_session_is_detached() {
  [[ -z "$(tmux_client_ttys "$TMUX_PANE")" ]]
}

tmux_session_name() {
  tmux display-message -p -t "$TMUX_PANE" '#{session_name}'
}

ancestor_processes() {
  local process=$PPID
  while (( process > 1 )); do
    echo "$process"
    process=$(ps -o ppid= -p "$process" | tr -d ' ')
  done
}

claude_tty() {
  local process no_tty="??" tty
  for process in $(ancestor_processes); do
    tty=$(ps -o tty= -p "$process" | tr -d ' ')
    if [[ "$tty" != "$no_tty" ]]; then
      echo "/dev/$tty"
      return
    fi
  done
}

session_tab_ttys() {
  if in_tmux; then tmux_client_ttys "$TMUX_PANE"; else claude_tty; fi
}

session_tab_is_current() {
  local current_tab_tty
  current_tab_tty=$(osascript -e 'tell application "iTerm2" to tty of current session of current tab of current window')
  session_tab_ttys | grep -qx "$current_tab_tty"
}

session_is_on_screen() {
  if in_tmux && ! pane_is_in_view; then return 1; fi
  iterm_is_frontmost && session_tab_is_current
}

go_to_tab() {
  local tab_ttys="$1"
  osascript - "$tab_ttys" <<'APPLESCRIPT'
on run {tabTtys}
  tell application "iTerm2"
    activate
    repeat with aWindow in windows
      repeat with aTab in tabs of aWindow
        repeat with aSession in sessions of aTab
          if tty of aSession is in paragraphs of tabTtys then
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

go_to_tmux_pane() {
  local pane="$1"
  go_to_tab "$(tmux_client_ttys "$pane")"
  tmux select-window -t "$pane"
  tmux select-pane -t "$pane"
}

command_going_to_session() {
  local destination=(go-to-tab "$(claude_tty)")
  if in_tmux; then destination=(go-to-tmux-pane "$TMUX_PANE"); fi
  printf '%q ' env "PATH=$PATH" "TMUX=${TMUX:-}" bash "$(realpath "$0")" "${destination[@]}"
}

session_whereabouts() {
  local directory="$1"
  if in_tmux && tmux_session_is_detached; then
    echo "attach to $(tmux_session_name)"
    return
  fi
  git -C "$directory" branch --show-current 2> /dev/null || true
}

claude_session_status() {
  local process session_file
  for process in $(ancestor_processes); do
    session_file="$HOME/.claude/sessions/$process.json"
    if [[ -f "$session_file" ]]; then
      jq -r '.status' "$session_file"
      return
    fi
  done
}

session_is_waiting_on_its_own_command() {
  local input="$1" waiting_on_background_command="shell"
  [[ $(jq -r '.notification_type' <<< "$input") == idle_prompt ]] || return 1
  [[ $(claude_session_status) == "$waiting_on_background_command" ]]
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

  local input
  input=$(cat)
  if session_is_waiting_on_its_own_command "$input"; then return; fi

  if ! command -v terminal-notifier > /dev/null; then
    report_broken_ping "terminal-notifier is missing" "Run: brew install terminal-notifier"
    return 1
  fi

  local session_id directory reason
  session_id=$(jq -r '.session_id' <<< "$input")
  directory=$(jq -r '.cwd' <<< "$input")
  reason=$(jq -r '.message' <<< "$input")

  local project_root whereabouts
  project_root=$(git -C "$directory" rev-parse --show-toplevel 2> /dev/null || echo "$directory")
  whereabouts=$(session_whereabouts "$directory")

  local banner=(-title "${project_root##*/}" -message "$reason" -sound default -group "$session_id")
  if [[ -n "$whereabouts" ]]; then banner+=(-subtitle "$whereabouts"); fi
  banner+=(-execute "$(command_going_to_session)")

  local notifications_not_allowed=3 notifier_status=0
  terminal-notifier "${banner[@]}" || notifier_status=$?
  if (( notifier_status == notifications_not_allowed )); then
    report_broken_ping "macOS has not allowed terminal-notifier" "Allow it in System Settings > Notifications"
  fi
  return "$notifier_status"
}

case "${1:-}" in
  go-to-tmux-pane) go_to_tmux_pane "$2" ;;
  go-to-tab) go_to_tab "$2" ;;
  *) ping ;;
esac
