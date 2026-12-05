# the tools the prompt shows, in its order, each with the argument that makes it
# print its version
_prompt_tools=(
  node --version
  go version
)

# _prompt_version_outside_mise: print the version of the tool named in $1 that
# runs where mise sets none, asked with the argument in $2; nothing where no
# such tool is there to run
_prompt_version_outside_mise() {
  local tool=$1 version_argument=$2
  local mise=${commands[mise]:A} tool_path
  for tool_path in ${(f)"$(whence -pa $tool)"}; do
    # a shim of mise hands over to the next one on `PATH`
    [[ ${tool_path:A} == $mise ]] && continue
    # the number alone, without the `v` or `go` a tool prints before it
    [[ $($tool_path $version_argument 2>/dev/null) =~ '[0-9]+(\.[0-9]+)+' ]] && print -r -- $MATCH
    return
  done
}

# _prompt_tool_versions: each tool of $_prompt_tools by its name in bold and the
# version that would run in the current directory; a tool that is not there to
# run is left out
_prompt_tool_versions() {
  local -A active_version
  local tool versions
  # one line per active tool: its name, then its versions in the order `PATH` has them
  while read -r tool versions; do
    active_version[$tool]=${versions%% *}
  done < <(mise current 2>/dev/null)

  local labels=() version_argument version
  for tool version_argument in $_prompt_tools; do
    version=${active_version[$tool]:-$(_prompt_version_outside_mise $tool $version_argument)}
    [[ -n $version ]] && labels+=("%B$tool%b ${version//\%/%%}")
  done
  print -r -- "$labels"
}
