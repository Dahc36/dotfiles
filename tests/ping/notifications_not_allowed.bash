source tests/utils.bash
source tests/ping_fakes.bash

test_body() {
  local tmp_dir="$1"

  fake_session_on_screen "$tmp_dir"
  echo "com.apple.Safari" > frontmost_app
  local not_authorized=3
  echo "$not_authorized" > terminal_notifier_status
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

  test_case "Exits non-zero" test "$status" != 0
  test_case "Says what is broken" grep -qx "macOS has not allowed terminal-notifier" error_banner
  test_case "Says how to fix it" grep -qx "Allow it in System Settings > Notifications" error_banner
}

in_temp_dir test_body
