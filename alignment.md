# Worktree helpers beside fzgwtcd

## Facts

- `fzgco`, `fzgrm` and `fzgwtcd` are zsh functions in `src/.zsh/git.zsh`, sourced by `.zshrc`.
  - A function there can `cd` the shell that calls it.
- `fzgco` and `fzgrm` share `_fzg_branches`, `_fzg_pr_states` and `_fzg_rows`.
- `fzgwtcd` moves the shell into a picked worktree.
  - `_fzg_worktrees` lists the worktrees, leaving out those whose directory is gone.
  - `_fzg_worktree_rows` turns them into rows that carry the worktree's path in a hidden field.
- `fzgco` and `fzgwtcd` show their list at once and fill the PR states in later, through `_fzg_pick`.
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
- `fzgwtrm` removes them.
- They live in `src/.zsh/git.zsh`, with `fzgwtcd`.
- Each picker's prompt names its action:
  - `fzgwt` shows `add worktree> `.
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

### `fzgwtrm`

- It shows the rows of `fzgwtcd`, with the worktree you stand in as the header.
- It marks several with tab, and is red like `fzgrm`: prompt, pointer and marks.
- It waits for the PR states before showing anything.
- It does not list the main checkout.
- Nothing runs `git worktree prune`.
- It removes the worktree and leaves its branch to `fzgrm`.
- It never forces.
  - A dirty worktree stays, with git's own error.
  - The other marked worktrees are still removed.

### How it ships

- No tests.
- The README stays as it is.
- No PR, as commits on `main`, one helper per commit:
  1. `fzgwtrm`
  2. `fzgwt`
