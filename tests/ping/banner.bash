source tests/utils.bash

test_body() {
  local tmp_dir="$1"

  mkdir bin
  printf '#!/bin/sh\nprintf "%%s %%s\\n" "$@" > "%s/banner"\n' "$tmp_dir" > bin/terminal-notifier
  chmod +x bin/terminal-notifier

  git init -q -b fix-login shop

  PATH="$tmp_dir/bin:$PATH" \
  bash ../src/.claude/ping.sh <<JSON
{
  "session_id": "session-1",
  "cwd": "$tmp_dir/shop",
  "message": "Claude needs your permission to use Bash"
}
JSON

  test_case "Titles the banner with the project" grep -qx -- "-title shop" banner
  test_case "Names the branch" grep -qx -- "-subtitle fix-login" banner
  test_case "Gives the reason" grep -qx -- "-message Claude needs your permission to use Bash" banner
  test_case "Plays the default sound" grep -qx -- "-sound default" banner
  test_case "Groups the banner by session" grep -qx -- "-group session-1" banner
}

in_temp_dir test_body
