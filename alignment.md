# fzgwt creates a worktree

## Facts

- `fzgco`, `fzgrm`, `fzgwtcd` and `fzgwtrm` are zsh functions in `src/.zsh/git.zsh`, sourced by `.zshrc`.
  - A function there can `cd` the shell that calls it.
- `_fzg_branches` lists the local branches, and `_fzg_rows` turns them into rows.
- `_fzg_worktrees` lists the worktrees, leaving out those whose directory is gone.
- `fzgco` and `fzgwtcd` show their list at once and fill the PR states in later, through `_fzg_pick`.
- git refuses to check out one branch in two worktrees.
- Nothing in `tests/` covers `git.zsh`.
- The README says nothing of the `fzg` helpers.

## Decisions

### The helpers

- `fzgwt` creates a worktree.
- It lives in `src/.zsh/git.zsh`, with `fzgwtcd` and `fzgwtrm`.
- Its picker's prompt names its action: `add worktree> `.

### Where worktrees live

- A worktree is a loose sibling of the main checkout, such as `~/code/dotfiles-pickers`.
- Its directory name is typed, never derived from the branch.

### `fzgwt`

1. A picker opens with `new branch` as its first row, under the cursor.
   1. NOTE: below it come the local branches without a worktree, with the date and PR state of `fzgco`.
   2. NOTE: the list shows at once and the PR states fill in later.
   3. NOTE: typed text only filters the rows.
2. Picking `new branch` asks for the branch's name in a typed prompt.
   1. NOTE: the branch starts at the commit you are on, with no fetch.
   2. NOTE: picking any other row uses that branch.
3. A typed prompt asks for the directory's name, prefilled with the main checkout's directory name and a `-`.
   1. NOTE: the prefill is editable like typed text.
   2. NOTE: the name is used exactly as typed.
   3. NOTE: the directory is created beside the main checkout, wherever the helper runs from.
4. The shell moves into the new worktree.

- An empty name at either prompt cancels, creating nothing.
- A name git rejects, or a path that already exists, fails with git's own error.
- `fzgwt` prepares nothing inside the worktree: no copied files, no installs, no `mise trust`.
- Branches that only exist on the remote are out.

### How it ships

- No tests.
- The README stays as it is.
- No PR, as one commit on `main`.
