# _prompt_tool_versions: node and go, each by its name in bold and the version
# mise has active in the current directory; a tool mise has none for is left out
_prompt_tool_versions() {
  local -A active_version
  local tool versions
  # one line per active tool: its name, then its versions in the order `PATH` has them
  while read -r tool versions; do
    active_version[$tool]=${versions%% *}
  done < <(mise current 2>/dev/null)

  local labels=()
  for tool in node go; do
    [[ -n ${active_version[$tool]} ]] && labels+=("%B$tool%b ${active_version[$tool]//\%/%%}")
  done
  print -r -- "$labels"
}
