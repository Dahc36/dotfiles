source tests/utils.bash

test_body() {
  local tmp_dir="$1"

  echo "mine" > home/.example

  HOME="$tmp_dir/home" \
  bash ../scripts/clean.bash > /dev/null

  test_case "Home file is untouched" test "$(cat home/.example)" = "mine"
}

in_temp_dir test_body
