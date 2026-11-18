#!/bin/bash

set -euo pipefail

input=$(cat)
session_id=$(jq -r '.session_id' <<< "$input")
directory=$(jq -r '.cwd' <<< "$input")
reason=$(jq -r '.message' <<< "$input")

project_root=$(git -C "$directory" rev-parse --show-toplevel 2> /dev/null || echo "$directory")
branch=$(git -C "$directory" branch --show-current 2> /dev/null || true)

banner=(-title "${project_root##*/}" -message "$reason" -sound default -group "$session_id")
if [[ -n "$branch" ]]; then banner+=(-subtitle "$branch"); fi

terminal-notifier "${banner[@]}"
