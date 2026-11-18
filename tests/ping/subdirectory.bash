source tests/utils.bash
source tests/ping_fakes.bash

test_body() {
  local tmp_dir="$1"

  fake_session_on_screen "$tmp_dir"
  echo "com.apple.Safari" > frontmost_app

  git init -q -b fix-login shop
  mkdir -p shop/app/models

  PATH="$tmp_dir/bin:$PATH" \
  TMUX=/tmp/tmux-501/default,1,0 \
  TMUX_PANE=%1 \
  bash ../src/.claude/ping.sh <<JSON
{
  "session_id": "session-1",
  "cwd": "$tmp_dir/shop/app/models",
  "message": "Claude is waiting for your input"
}
JSON

  test_case "Titles the banner with the project, not the subdirectory" grep -qx -- "-title shop" banner
  test_case "Names the branch" grep -qx -- "-subtitle fix-login" banner
}

in_temp_dir test_body
