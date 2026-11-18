source tests/utils.bash
source tests/ping_fakes.bash

test_body() {
  local tmp_dir="$1"

  fake_session_on_screen "$tmp_dir"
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

  test_case "Posts no banner when any of the session's tabs is the current one" test ! -e banner
}

in_temp_dir test_body
