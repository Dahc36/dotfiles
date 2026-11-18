source tests/utils.bash
source tests/ping_fakes.bash

test_body() {
  local tmp_dir="$1"

  fake_session_on_screen "$tmp_dir"
  echo "/dev/ttys002" > current_tab_tty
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

  # macOS runs the click with neither this PATH nor the tmux variables
  env -i /bin/sh -c "$(sed -n 's/^-execute //p' banner)"

  test_case "Posts the banner" test -e banner
  test_case "Looks for the tab by Claude's own terminal" grep -qx "/dev/ttys001" tab_selected_among_ttys
  test_case "Selects nothing in tmux" test ! -e tmux_selections
}

in_temp_dir test_body
