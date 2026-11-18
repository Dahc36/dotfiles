source tests/utils.bash
source tests/ping_fakes.bash

test_body() {
  local tmp_dir="$1"

  fake_session_on_screen "$tmp_dir"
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
  local status=$?

  test_case "Exits zero" test "$status" = 0
  test_case "Posts no banner" test ! -e banner
}

in_temp_dir test_body
