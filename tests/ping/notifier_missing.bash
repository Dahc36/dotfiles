source tests/utils.bash
source tests/ping_fakes.bash

test_body() {
  local tmp_dir="$1"

  fake_session_on_screen "$tmp_dir"
  echo "com.apple.Safari" > frontmost_app
  rm bin/terminal-notifier
  git init -q -b fix-login shop

  # the usual PATH may hold the real terminal-notifier
  PATH="$tmp_dir/bin:/usr/bin:/bin" \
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

  test_case "Exits non-zero" test "$status" != 0
  test_case "Says what is broken" grep -qx "terminal-notifier is missing" error_banner
  test_case "Says how to fix it" grep -qx "Run: brew install terminal-notifier" error_banner
}

in_temp_dir test_body
