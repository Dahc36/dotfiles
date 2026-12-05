# the tools the prompt shows, in its order
_prompt_tools=(
  node
  go
  ruby
  java
)

# a chef hat, which only a Nerd Font draws, in the pink of mise's landing page
_prompt_mise_icon='%F{#ed9fbc}󰭼%f'

# _prompt_tool_versions: after the icon of mise, each tool of $_prompt_tools
# mise has a version active for in the current directory, by its name in bold
# and that version; nothing where mise has none of them active
_prompt_tool_versions() {
  local -A active_version
  local tool versions
  # one line per active tool: its name, then its versions in the order `PATH` has them
  while read -r tool versions; do
    active_version[$tool]=${versions%% *}
  done < <(mise current 2>/dev/null)

  local labels=()
  for tool in $_prompt_tools; do
    [[ -n ${active_version[$tool]} ]] && labels+=("%B$tool%b ${active_version[$tool]//\%/%%}")
  done
  (( $#labels )) || return 0
  print -r -- "$_prompt_mise_icon $labels"
}
