# the tools the prompt shows, in its order, each with the argument that makes it
# print its version
_prompt_tools=(
  node --version
  go version
)

# the icon of each source a version comes from, which only a Nerd Font draws
typeset -A _prompt_source_icons=(
  mise      '%F{#ed9fbc}󰭼%f' # a chef hat, in the pink of mise's landing page
  homebrew  '%F{#ffd79a}󰂘%f' # a beer mug
  elsewhere '󰋖'              # a question mark
)

# _prompt_tool_outside_mise: print the source and the version of the tool named
# in $1 that runs where mise sets none, its version asked with the argument in
# $2; nothing where no such tool is there to run
_prompt_tool_outside_mise() {
  local tool=$1 version_argument=$2
  local mise=${commands[mise]:A} tool_path
  for tool_path in ${(f)"$(whence -pa $tool)"}; do
    # a shim of mise hands over to the next one on `PATH`
    [[ ${tool_path:A} == $mise ]] && continue
    local version_source=elsewhere
    [[ -n $HOMEBREW_PREFIX && $tool_path == $HOMEBREW_PREFIX/* ]] && version_source=homebrew
    # the number alone, without the `v` or `go` a tool prints before it
    [[ $($tool_path $version_argument 2>/dev/null) =~ '[0-9]+(\.[0-9]+)+' ]] && print -r -- $version_source $MATCH
    return
  done
}

# _prompt_tool_versions: each tool of $_prompt_tools by the icon of the source
# it comes from, its name in bold and the version that would run in the current
# directory; a tool that is not there to run is left out
_prompt_tool_versions() {
  local -A active_version
  local tool versions
  # one line per active tool: its name, then its versions in the order `PATH` has them
  while read -r tool versions; do
    active_version[$tool]=${versions%% *}
  done < <(mise current 2>/dev/null)

  local labels=() version_argument version_source version
  for tool version_argument in $_prompt_tools; do
    if [[ -n ${active_version[$tool]} ]]; then
      version_source=mise version=${active_version[$tool]}
    else
      read -r version_source version < <(_prompt_tool_outside_mise $tool $version_argument) || continue
    fi
    labels+=("${_prompt_source_icons[$version_source]} %B$tool%b ${version//\%/%%}")
  done
  print -r -- "$labels"
}
