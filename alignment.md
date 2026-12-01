# Worktree helpers beside fzgco and fzgrm

## Facts

- `fzgco` and `fzgrm` are zsh functions in `src/.zsh/git.zsh`, sourced by `.zshrc`.
  - A function there can `cd` the shell that calls it.
- They share `_fzg_branches`, `_fzg_pr_states` and `_fzg_rows`.
- `fzgco` shows its list at once and fills the PR states in later.
- `fzgrm` waits for GitHub before showing anything.
- git refuses to check out one branch in two worktrees.
- `git worktree remove` deletes the directory and leaves the branch.
- `git worktree remove` refuses a dirty worktree unless given `--force`.
- git never removes the main checkout.
- git keeps the record of a worktree whose directory was deleted by hand, until `git worktree prune`.
- No repo under `~/code` has a worktree yet.
- Nothing in `tests/` covers `git.zsh`.
- The README says nothing of the `fzg` helpers.

## Decisions

### The helpers

- `fzgwt` creates a worktree.
- `fzgwtcd` moves the shell into one.
- `fzgwtrm` removes them.
- They live in `src/.zsh/git.zsh`, with the branch pair.
- Each picker's prompt names its action:
  - `fzgwt` shows `add worktree> `.
  - `fzgwtcd` shows `cd worktree> `.
  - `fzgwtrm` shows `remove worktree> `.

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

### The worktree row

- `fzgwtcd` and `fzgwtrm` show the same row.
- Its columns, in order:
  - directory name
  - branch
  - last commit date
  - PR state, colored as in the branch pair
- A dirty worktree has a yellow `*` right after its branch name.
  - Uncommitted changes and untracked files both count as dirty.
- The worktree you stand in is the header, and can't be picked.
- The rest are sorted by commit date, as in `fzgco`.
- A worktree with a detached HEAD shows `(detached)` as its branch, and no PR state.
- A worktree whose directory is gone is left out of every picker.
  - Nothing runs `git worktree prune`.

### `fzgwtcd`

- It lists the main checkout like any other worktree.
- It shows its list at once and fills the PR states in later.
- It always lands at the picked worktree's root.

### `fzgwtrm`

- It marks several with tab, and is red like `fzgrm`: prompt, pointer and marks.
- It waits for the PR states before showing anything.
- It does not list the main checkout.
- It removes the worktree and leaves its branch to `fzgrm`.
- It never forces.
  - A dirty worktree stays, with git's own error.
  - The other marked worktrees are still removed.

### How it ships

- No tests.
- The README stays as it is.
- No PR, as commits on `main`, one helper per commit:
  1. `fzgwtcd`, which brings the worktree list and its rows
  2. `fzgwtrm`
  3. `fzgwt`
