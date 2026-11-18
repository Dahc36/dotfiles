source tests/utils.bash

test_body() {
  local tmp_dir="$1"

  mkdir bin
  printf '#!/bin/sh\nprintf "%%s %%s\\n" "$@" > "%s/banner"\n' "$tmp_dir" > bin/terminal-notifier
  chmod +x bin/terminal-notifier

  git init -q -b fix-login shop
  mkdir -p shop/app/models

  PATH="$tmp_dir/bin:$PATH" \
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
