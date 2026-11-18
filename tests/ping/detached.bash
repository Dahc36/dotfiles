source tests/utils.bash
source tests/ping_fakes.bash

test_body() {
  local tmp_dir="$1"

  fake_session_on_screen "$tmp_dir"
  : > session_client_ttys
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

  test_case "Names the tmux session to attach to" grep -qx -- "-subtitle attach to shop-fix" banner
  test_case "Leaves the branch out" bash -c '! grep -q "fix-login" banner'

  # macOS runs the click with neither this PATH nor the tmux variables
  env -i /bin/sh -c "$(sed -n 's/^-execute //p' banner)"

  test_case "Selects no tab" test "$(cat tab_selected_among_ttys)" = ""
}

in_temp_dir test_body
