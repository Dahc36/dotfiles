source tests/utils.bash
source tests/ping_fakes.bash

test_body() {
  local tmp_dir="$1"

  fake_session_on_screen "$tmp_dir"
  echo "com.apple.Safari" > frontmost_app
  fake_session_status "$tmp_dir" shell
  git init -q -b fix-login shop

  HOME="$tmp_dir" \
  PATH="$tmp_dir/bin:$PATH" \
  TMUX=/tmp/tmux-501/default,1,0 \
  TMUX_PANE=%1 \
  bash ../src/.claude/ping.sh <<JSON
{
  "session_id": "session-1",
  "cwd": "$tmp_dir/shop",
  "message": "Claude needs your permission to use Bash",
  "notification_type": "permission_prompt"
}
JSON
  local status=$?

  test_case "Posts the banner" grep -qx -- "-message Claude needs your permission to use Bash" banner
}

in_temp_dir test_body
