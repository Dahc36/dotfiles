source tests/utils.bash

test_body() {
  local tmp_dir="$1"
  local repo="$tmp_dir/home/dotfiles"

  # the repo lives in home, as it does on a real machine
  mkdir -p "$repo/src" "$repo/backup/test_backup"
  ln -s "$repo/src/.example" "$repo/backup/test_backup/.example"

  ( cd "$repo" && HOME="$tmp_dir/home" bash "$tmp_dir/../scripts/clean.bash" > /dev/null )

  test_case "Backup symlink is untouched" test -L "$repo/backup/test_backup/.example"
}

in_temp_dir test_body
