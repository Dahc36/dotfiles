source tests/utils.bash

test_body() {
  local tmp_dir="$1"

  mkdir -p home/.config/zsh
  ln -s "$tmp_dir/src/.config/zsh/git.zsh" home/.config/zsh/git.zsh

  local output
  output=$(HOME="$tmp_dir/home" bash ../scripts/clean.bash)

  test_case "Removes symlink from home" test ! -L home/.config/zsh/git.zsh
  test_case "Prints the unlinked path" test "$output" = "unlinked ~/.config/zsh/git.zsh"
}

in_temp_dir test_body
