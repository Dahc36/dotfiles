source tests/utils.bash
source tests/ping_fakes.bash

test_body() {
  local tmp_dir="$1"

  fake_session_on_screen "$tmp_dir"
  git init -q -b fix-login shop

  PATH="$tmp_dir/bin:$PATH" \
  env -u TMUX -u TMUX_PANE \
  bash ../src/.claude/ping.sh <<JSON
{
  "session_id": "session-1",
  "cwd": "$tmp_dir/shop",
  "message": "Claude is waiting for your input"
}
JSON

  test_case "Posts no banner when Claude's own tab is the current one" test ! -e banner
}

in_temp_dir test_body
