source tests/utils.bash

test_body() {
  local tmp_dir="$1"

  local output
  output=$(HOME="$tmp_dir/home" bash ../scripts/clean.bash)

  test_case "Prints nothing to clean" test "$output" = "Nothing to clean"
}

in_temp_dir test_body
