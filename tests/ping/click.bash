source tests/utils.bash
source tests/ping_fakes.bash

test_body() {
  local tmp_dir="$1"

  fake_session_on_screen "$tmp_dir"
  echo "com.apple.Safari" > frontmost_app
  printf '/dev/ttys004\n/dev/ttys001\n' > session_client_ttys
  git init -q -b fix-login shop

  PATH="$tmp_dir/bin:$PATH" \
  TMUX=/tmp/tmux-501/default,1,0 \
  TMUX_PANE=%1 \
  bash ../src/.claude/ping.sh <<JSON
{
  "session_id": "session-1",
  "cwd": "$tmp_dir/shop",
  "message": "Claude is waiting for your input"
}
JSON

  # macOS runs the click with neither this PATH nor the tmux variables
  env -i /bin/sh -c "$(sed -n 's/^-execute //p' banner)"

  test_case "Looks for the tab among the session's clients" diff session_client_ttys tab_selected_among_ttys
  test_case "Selects the tmux window" grep -qx -- "select-window -t %1" tmux_selections
  test_case "Selects the tmux pane" grep -qx -- "select-pane -t %1" tmux_selections
}

in_temp_dir test_body
