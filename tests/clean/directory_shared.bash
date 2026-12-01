source tests/utils.bash

test_body() {
  local tmp_dir="$1"

  mkdir -p home/.config/zsh
  echo "mine" > home/.config/other
  ln -s "$tmp_dir/src/.config/zsh/git.zsh" home/.config/zsh/git.zsh

  HOME="$tmp_dir/home" \
  bash ../scripts/clean.bash > /dev/null

  test_case "Prunes the emptied parent" test ! -e home/.config/zsh
  test_case "Keeps the folder that still holds something" test -d home/.config
  test_case "Keeps the file next to it" test "$(cat home/.config/other)" = "mine"
}

in_temp_dir test_body
