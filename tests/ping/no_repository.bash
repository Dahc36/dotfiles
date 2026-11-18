source tests/utils.bash
source tests/ping_fakes.bash

test_body() {
  local tmp_dir="$1"

  fake_session_on_screen "$tmp_dir"
  echo "com.apple.Safari" > frontmost_app

  mkdir notes

  # the temp dir sits inside this repo, which git must not find
  PATH="$tmp_dir/bin:$PATH" \
  TMUX=/tmp/tmux-501/default,1,0 \
  TMUX_PANE=%1 \
  GIT_CEILING_DIRECTORIES="$tmp_dir" \
  bash ../src/.claude/ping.sh <<JSON
{
  "session_id": "session-1",
  "cwd": "$tmp_dir/notes",
  "message": "Claude is waiting for your input"
}
JSON
  local status=$?

  test_case "Exits zero" test "$status" = 0
  test_case "Titles the banner with the directory" grep -qx -- "-title notes" banner
  test_case "Leaves the branch line out" test -z "$(grep -- "^-subtitle" banner)"
  test_case "Gives the reason" grep -qx -- "-message Claude is waiting for your input" banner
}

in_temp_dir test_body
