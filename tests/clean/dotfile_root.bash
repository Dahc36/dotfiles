source tests/utils.bash

test_body() {
  local tmp_dir="$1"

  ln -s "$tmp_dir/src/.example" home/.example

  local output
  output=$(HOME="$tmp_dir/home" bash ../scripts/clean.bash)

  test_case "Removes symlink from home" test ! -L home/.example
  test_case "Prints the unlinked path" test "$output" = "unlinked ~/.example"
  test_case "Keeps home itself" test -d home
}

in_temp_dir test_body
