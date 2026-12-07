# Alignment: fzgwtrm will not remove open worktrees

## Facts

- `fzgwtrm` lives in `src/.zsh/git.zsh`.
  - It builds its rows with `_fzg_worktrees` and `_fzg_worktree_rows`.
  - The worktree you stand in is its header row, which cannot be picked.
- A worktree is open when a process stands in it.
  - `_fzg_worktrees` puts the gear in the field after the dirty `*` of each open worktree.
  - `_fzg_worktree_rows` shows that gear after the directory name.
- `git worktree remove` refuses a dirty worktree.
  - It removes a clean one even while a process stands in it.
- fzf has no disabled state for a single row.
  - Rows under `--header-lines` cannot be focused or picked.
  - They stay visible while a query filters the list.
- No test and no README line covers the pickers.

## Decisions

- `fzgwtrm` turns open worktrees into header rows.
  - They sort right under the worktree you stand in.
  - They cannot be picked.
  - No key lifts the block.
- The work ships with no PR.
