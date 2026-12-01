source tests/utils.bash

test_body() {
  local tmp_dir="$1"

  echo "tracked" > src/.example
  ln -s "$tmp_dir/src/.example" home/.elsewhere

  HOME="$tmp_dir/home" \
  bash ../scripts/clean.bash > /dev/null

  test_case "Home symlink is untouched" test "$(readlink home/.elsewhere)" = "$tmp_dir/src/.example"
}

in_temp_dir test_body
