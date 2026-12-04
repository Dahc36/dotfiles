# _fzg_branches: one tab-separated line per local branch, current branch first,
# then by commit date: name, last commit date, and `merged` when the default
# branch already contains it (empty otherwise)
_fzg_branches() {
  local listed
  listed=$(git branch --sort=committerdate --sort=-HEAD --format='%(refname:lstrip=2)%09%(committerdate:relative)') || return
  [[ -n $listed ]] || return 1

  local -A merged
  local default line
  if default=$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD); then
    for line in ${(f)"$(git branch --merged "$default" --format='%(refname:lstrip=2)')"}; do
      merged[$line]=1
    done
  fi

  for line in ${(f)listed}; do
    printf '%s\t%s\n' "$line" "${merged[${line%%$'\t'*}]:+merged}"
  done
}

# _fzg_pr_states: fill the status of each line read from stdin with the branch's
# PR state on GitHub; when the fetch fails every status becomes `?` and the
# return is non-zero
_fzg_pr_states() {
  local lines=(${(f)"$(cat)"})
  (( $#lines )) || return 0

  # PRs are looked up by head branch name: GitHub deletes the remote branch once merged
  local query='query($owner:String!,$name:String!' fields='' args=() i
  for i in {1..$#lines}; do
    query+=",\$b$i:String!"
    fields+="b$i:pullRequests(headRefName:\$b$i,first:1,orderBy:{field:UPDATED_AT,direction:DESC}){nodes{number state isDraft}} "
    args+=(-f "b$i=${lines[$i]%%$'\t'*}")
  done
  query+="){repository(owner:\$owner,name:\$name){$fields}}"
  # one line per branch with a PR: branch index, PR number, state (DRAFT when open as a draft)
  local jq='.data.repository | to_entries[] | select(.value.nodes[0]) | .value.nodes[0] as $pr
    | "\(.key | ltrimstr("b")) \($pr.number) \(if $pr.state == "OPEN" and $pr.isDraft then "DRAFT" else $pr.state end)"'

  local prs
  if ! prs=$(gh api graphql -F owner='{owner}' -F name='{repo}' "${args[@]}" -f query="$query" --jq "$jq" 2>/dev/null); then
    for i in {1..$#lines}; do
      printf '%s\t?\n' "${lines[$i]%$'\t'*}"
    done
    return 1
  fi

  local statuses=()
  for i in {1..$#lines}; do
    statuses[$i]="no PR"
    [[ ${lines[$i]##*$'\t'} == merged ]] && statuses[$i]="no PR, merged"
  done
  local line number state
  for line in ${(f)prs}; do
    read -r i number state <<< "$line"
    case $state in
      MERGED) statuses[$i]="merged #$number" ;;
      CLOSED) statuses[$i]="closed #$number" ;;
      DRAFT) statuses[$i]="draft #$number" ;;
      OPEN) statuses[$i]="open #$number" ;;
    esac
  done
  for i in {1..$#lines}; do
    printf '%s\t%s\n' "${lines[$i]%$'\t'*}" "${statuses[$i]}"
  done
}

# _fzg_status_color: set REPLY to the color of a PR status: merged green, closed
# red, draft and open yellow, dim for the `…` of one still to come, none otherwise
_fzg_status_color() {
  case $1 in
    *merged*) REPLY=$'\e[32m' ;;
    closed*) REPLY=$'\e[31m' ;;
    draft*|open*) REPLY=$'\e[33m' ;;
    …) REPLY=$'\e[2m' ;;
    *) REPLY='' ;;
  esac
}

# _fzg_rows: turn the tab-separated lines read from stdin into aligned fzf rows,
# coloring the status, with `…` where it is still empty
_fzg_rows() {
  local names=() dates=() statuses=() line
  for line in ${(f)"$(cat)"}; do
    names+=("${line%%$'\t'*}")
    dates+=("${${line#*$'\t'}%%$'\t'*}")
    statuses+=("${${line##*$'\t'}:-…}")
  done

  local -i name_width=0 date_width=0 i
  for i in {1..$#names}; do
    (( ${#names[$i]} > name_width )) && name_width=${#names[$i]}
    (( ${#dates[$i]} > date_width )) && date_width=${#dates[$i]}
  done

  local reset=$'\e[m' REPLY
  for i in {1..$#names}; do
    _fzg_status_color "${statuses[$i]}"
    printf '%-*s  %-*s  %s%s%s\n' \
      $name_width "${names[$i]}" \
      $date_width "${dates[$i]}" \
      "$REPLY" "${statuses[$i]}" "${REPLY:+$reset}"
  done
}

# the row fzgwt offers above the branches; no branch name holds a space
_fzg_new_branch_row='new branch'

# _fzg_new_branch_rows: the rows of _fzg_rows for the lines read from stdin,
# under $_fzg_new_branch_row
_fzg_new_branch_rows() {
  local lines
  lines=$(cat)
  echo "$_fzg_new_branch_row"
  [[ -z $lines ]] || _fzg_rows <<< "$lines"
}

# _fzg_main_checkout: print the path of the main checkout, from any worktree
_fzg_main_checkout() {
  local listed
  listed=$(git worktree list --porcelain) || return
  # git lists the main checkout first
  listed=${listed%%$'\n'*}
  echo "${listed#worktree }"
}

# _fzg_worktrees: one tab-separated line per worktree whose directory exists,
# the one you stand in first, then by commit date: branch (empty on a detached
# HEAD), path, `*` when dirty (empty otherwise), last commit date, and `merged`
# when the default branch already contains the branch (empty otherwise)
_fzg_worktrees() {
  local current listed
  current=$(git rev-parse --show-toplevel) || return
  listed=$(git worktree list --porcelain) || return

  local -A merged
  local line
  for line in ${(f)"$(_fzg_branches)"}; do
    merged[${line%%$'\t'*}]=${line##*$'\t'}
  done

  # each line starts with two sort keys, cut once sorted: 0 for the worktree
  # you stand in, and the commit's timestamp
  local dir branch stamp dirty rank
  for line in ${(f)listed}; do
    case $line in
      worktree\ *) dir=${line#worktree }; continue ;;
      branch\ *) branch=${line#branch refs/heads/} ;;
      detached) branch='' ;;
      *) continue ;;
    esac
    [[ -d $dir ]] || continue
    stamp=$(git -C "$dir" log -1 --format='%ct%x09%cr')
    dirty=''
    [[ -n $(git -C "$dir" status --porcelain) ]] && dirty='*'
    rank=1
    [[ $dir == $current ]] && rank=0
    printf '%d\t%s\t%s\t%s\t%s\t%s\t%s\n' $rank \
      "${stamp%%$'\t'*}" "$branch" "$dir" "$dirty" "${stamp#*$'\t'}" "${merged[$branch]}"
  done | sort -t $'\t' -k1,1n -k2,2n | cut -f3-
}

# _fzg_worktree_rows: turn the worktree lines read from stdin into fzf rows of
# two tab-separated fields: the aligned columns to show (directory name, branch
# with a yellow `*` when dirty, date, colored status) and the worktree's path;
# a detached HEAD shows `(detached)` as its branch and no status
_fzg_worktree_rows() {
  local names=() branches=() marks=() dates=() statuses=() dirs=() line fields
  for line in ${(f)"$(cat)"}; do
    fields=("${(@ps:\t:)line}")
    dirs+=("${fields[2]}")
    names+=("${fields[2]:t}")
    marks+=("${fields[3]}")
    dates+=("${fields[4]}")
    if [[ -n ${fields[1]} ]]; then
      branches+=("${fields[1]}")
      statuses+=("${fields[5]:-…}")
    else
      branches+=('(detached)')
      statuses+=('')
    fi
  done

  local -i name_width=0 branch_width=0 date_width=0 i width
  for i in {1..$#names}; do
    (( ${#names[$i]} > name_width )) && name_width=${#names[$i]}
    width=$(( ${#branches[$i]} + ${#marks[$i]} ))
    (( width > branch_width )) && branch_width=$width
    (( ${#dates[$i]} > date_width )) && date_width=${#dates[$i]}
  done

  local yellow=$'\e[33m' reset=$'\e[m' REPLY
  for i in {1..$#names}; do
    _fzg_status_color "${statuses[$i]}"
    printf '%-*s  %s%s%s%*s  %-*s  %s%s%s\t%s\n' \
      $name_width "${names[$i]}" \
      "${branches[$i]}" "${marks[$i]:+$yellow}${marks[$i]}" "${marks[$i]:+$reset}" \
      $(( branch_width - ${#branches[$i]} - ${#marks[$i]} )) '' \
      $date_width "${dates[$i]}" \
      "$REPLY" "${statuses[$i]}" "${REPLY:+$reset}" \
      "${dirs[$i]}"
  done
}

# _fzg_pick: print the row picked with fzf among the lines in $3, which the
# function named in $2 turns into rows; the list shows at once and the PR states
# fill in when GitHub answers, a failed fetch being reported under the name in
# $1; any further argument goes to fzf
_fzg_pick() {
  local caller=$1 rows=$2 lines=$3
  shift 3

  # in a directory of its own: at a name `mktemp -u` just used for a file, the
  # fifo gets opened by whatever watches new files, which breaks its writer
  local fifo_dir fifo
  fifo_dir=$(mktemp -d) || return
  fifo=$fifo_dir/pr_states
  mkfifo "$fifo" || return
  # without job control the shell stays quiet about the job
  setopt localoptions nomonitor
  ( setopt pipefail; _fzg_pr_states <<< "$lines" | $rows > "$fifo" ) &
  local job=$!

  # once fzf has shown the fast list it swaps in the fifo's content
  $rows <<< "$lines" | fzf --layout=reverse --header-lines=1 --ansi "$@" \
    --bind "load:unbind(load)+reload-sync(cat '$fifo')"
  local fzf_status=$?

  if kill -0 $job 2>/dev/null; then
    # a fetch still running dies on its own once it writes to the dead pipe
    kill $job
  elif ! wait $job; then
    echo "$caller: could not fetch PR state" >&2
  fi
  rm -r "$fifo_dir"
  return $fzf_status
}

# pick a local branch with fzf and check it out; the list shows at once
# and the PR states fill in when GitHub answers
fzgco() {
  local lines picked
  lines=$(_fzg_branches) || return
  picked=$(_fzg_pick fzgco _fzg_rows "$lines" --prompt='checkout> ') || return

  git checkout "${picked%% *}"
}

# pick local branches with fzf (tab marks several) and delete them;
fzgrm() {
  local lines
  lines=$(_fzg_branches) || return
  lines=$(_fzg_pr_states <<< "$lines") || echo "fzgrm: could not fetch PR state" >&2

  local picked
  # red so it is never mistaken for fzgco
  picked=$(_fzg_rows <<< "$lines" | fzf --layout=reverse --header-lines=1 --multi --ansi \
    --prompt='delete> ' --color='prompt:red,pointer:red,marker:red') || return

  local line
  for line in ${(f)picked}; do
    git branch -D "${line%% *}"
  done
}

# create a worktree beside the main checkout and move the shell into it: pick
# with fzf a local branch that has no worktree, or `new branch` to name one
# starting at the commit you are on, then type the directory's name; an empty
# name cancels
fzgwt() {
  local main_checkout lines
  main_checkout=$(_fzg_main_checkout) || return
  lines=$(_fzg_branches) || return

  local -A has_worktree
  local line
  for line in ${(f)"$(git worktree list --porcelain)"}; do
    [[ $line == branch\ * ]] && has_worktree[${line#branch refs/heads/}]=1
  done
  local free=()
  for line in ${(f)lines}; do
    (( ${+has_worktree[${line%%$'\t'*}]} )) || free+=("$line")
  done

  local picked
  # no header: the branch you are on has a worktree, so it is not listed
  picked=$(_fzg_pick fzgwt _fzg_new_branch_rows "${(F)free}" \
    --prompt='add worktree> ' --header-lines=0) || return

  local create=() start=HEAD
  if [[ $picked == $_fzg_new_branch_row ]]; then
    local branch=''
    vared -p 'new branch> ' branch || return
    [[ -n $branch ]] || return 1
    create=(-b "$branch")
  else
    start=${picked%% *}
  fi

  local name="${main_checkout:t}-"
  vared -p 'directory> ' name || return
  [[ -n $name ]] || return 1

  local dir="${main_checkout:h}/$name"
  git worktree add "${create[@]}" "$dir" "$start" || return
  cd "$dir"
}

# pick a worktree with fzf and move the shell to its root; the list shows at
# once and the PR states fill in when GitHub answers
fzgwtcd() {
  local lines picked
  lines=$(_fzg_worktrees) || return
  picked=$(_fzg_pick fzgwtcd _fzg_worktree_rows "$lines" \
    --prompt='cd worktree> ' --delimiter=$'\t' --with-nth=1) || return

  cd "${picked##*$'\t'}"
}

# pick worktrees with fzf (tab marks several) and remove them, leaving their
# branches; the main checkout cannot be picked, and a dirty worktree stays
fzgwtrm() {
  local lines main_checkout
  lines=$(_fzg_worktrees) || return
  main_checkout=$(_fzg_main_checkout) || return

  # the first line is the worktree you stand in, kept as the header
  local kept=() line dir
  for line in ${(f)lines}; do
    dir=${${line#*$'\t'}%%$'\t'*}
    (( $#kept )) && [[ $dir == $main_checkout ]] && continue
    kept+=("$line")
  done
  lines=$(_fzg_pr_states <<< "${(F)kept}") || echo "fzgwtrm: could not fetch PR state" >&2

  local picked
  # red like fzgrm, so it is never mistaken for fzgwtcd
  picked=$(_fzg_worktree_rows <<< "$lines" | fzf --layout=reverse --header-lines=1 --multi --ansi \
    --prompt='remove worktree> ' --delimiter=$'\t' --with-nth=1 \
    --color='prompt:red,pointer:red,marker:red') || return

  for line in ${(f)picked}; do
    git worktree remove "${line##*$'\t'}"
  done
}

# pick changed files with fzf (tab marks several) and open them in VS Code
fzgcode() {
  local root
  root=$(git rev-parse --show-toplevel) || return

  local yellow=$'\e[33m' green=$'\e[32m' reset=$'\e[m'
  # from the root, as ls-files only lists under the cwd; quotePath off keeps
  # non-ASCII names as they are instead of octal escapes
  local changed=$({
    git -C "$root" -c core.quotePath=false diff --name-only --diff-filter=d HEAD |
      sed "s/.*/$yellow&$reset/"
    git -C "$root" -c core.quotePath=false ls-files --others --exclude-standard |
      sed "s/.*/$green&$reset/"
  })
  if [[ -z $changed ]]; then
    echo "Nothing changed" >&2
    return 1
  fi

  local files
  files=$(fzf --layout=reverse --multi --ansi <<< "$changed") || return

  local file paths=()
  for file in ${(f)files}; do
    paths+=("$root/$file")
  done
  code "${paths[@]}"
}
