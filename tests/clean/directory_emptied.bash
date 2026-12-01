source tests/utils.bash

test_body() {
  local tmp_dir="$1"

  mkdir -p home/.config/zsh
  ln -s "$tmp_dir/src/.config/zsh/git.zsh" home/.config/zsh/git.zsh

  local output
  output=$(HOME="$tmp_dir/home" bash ../scripts/clean.bash)

  test_case "Prunes the emptied parent" test ! -e home/.config/zsh
  test_case "Prunes the emptied grandparent" test ! -e home/.config
  test_case "Keeps home itself" test -d home
  test_case "Prints no line for pruned folders" test "$output" = "unlinked ~/.config/zsh/git.zsh"
}

in_temp_dir test_body
