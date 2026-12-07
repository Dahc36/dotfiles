# Alignment: the worktree pickers mark open worktrees, and fzgwtrm will not remove them

## Facts

- `fzgwtcd` and `fzgwtrm` live in `src/.zsh/git.zsh`.
  - Both build their rows with `_fzg_worktrees` and `_fzg_worktree_rows`.
  - A row shows the directory name, the branch, a yellow `*` when dirty, the last commit date and the PR state.
  - The worktree you stand in is the header row of both, which cannot be picked.
  - Both stop when `_fzg_worktrees` fails.
- Nothing in a row says whether a process stands in the worktree.
- `git worktree remove` refuses a dirty worktree.
  - It removes a clean one even while a process stands in it.
- `lsof -a -d cwd -u $USER -Fn` lists the working directory of every process the user owns.
  - It answers in a fraction of a second.
  - It exits 0 when it works.
  - It spells each path with its symlinks resolved.
- fzf has no disabled state for a single row.
  - Rows under `--header-lines` cannot be focused or picked.
  - They stay visible while a query filters the list.
- Hack Nerd Font is installed and has the gear `md-cog` at `U+F0493`.
  - The prompt already draws an icon from the same range.
  - `fzf --ansi` passes the icon through untouched.
- No test and no README line covers the pickers.

## Decisions

- A worktree is open when a process stands in it.
  - The process's working directory is the worktree's path, or below it.
  - One `lsof` call answers for every worktree.
  - A process in a nested worktree also marks the worktree around it.
- The worktree you stand in is never marked.
- The marker is the gear `md-cog`.
  - It is cyan.
  - It sits after the directory name, with a space between them.
  - `git.zsh` writes it as the escape `$'\U000F0493'`, with its name in a comment.
  - The row shows no program names and no count.
- `fzgwtcd` shows the marker.
  - Its open worktrees stay pickable and in date order.
- `fzgwtrm` shows the marker and turns open worktrees into header rows.
  - They sort right under the worktree you stand in.
  - They cannot be picked.
  - No key lifts the block.
- When the `lsof` lookup fails, both pickers print that the processes could not be listed, and do not open.
- The work ships with no PR.
