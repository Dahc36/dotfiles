#!/usr/bin/env bash

set -euo pipefail

src_abs_path="$PWD/src"

if [[ ! -d "$src_abs_path" ]]; then
  echo "No src/ in $PWD, run from the repo root" >&2
  exit 1
fi

prune_empty_parents() {
  local folder="${1%/*}"
  while [[ "$folder" != "$HOME" ]] && rmdir "$folder" 2> /dev/null; do
    folder="${folder%/*}"
  done
}

# collected first: pruning while find walks could remove a folder it is still in
# macOS denies find some protected folders, and those errors are silenced
links_into_src=()
while IFS= read -r -d '' link; do
  links_into_src+=("$link")
done < <(find "$HOME" -path "$PWD" -prune -o -type l -lname "$src_abs_path/*" -print0 2> /dev/null)

cleaned=false
for link in ${links_into_src[@]+"${links_into_src[@]}"}; do
  if [[ -e "$link" ]]; then
    continue
  fi

  rm "$link"
  prune_empty_parents "$link"
  echo "unlinked ~${link#"$HOME"}"
  cleaned=true
done

if [[ "$cleaned" == false ]]; then
  echo "Nothing to clean"
fi
