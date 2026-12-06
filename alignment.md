# Alignment: a shortcut for `git worktree add` instead of fzgwt

## Facts

- `fzgwt` lives in `src/.zsh/git.zsh`.
  - It picks a branch with fzf, or names a new one.
  - It asks for the directory's name and puts the worktree beside the main checkout.
  - It moves the shell into the new worktree.
- Oh My Zsh's git plugin is loaded in `src/.zshrc`, and already defines the shortcuts:
  - `gwt` is `git worktree`
  - `gwta` is `git worktree add`
  - `gwtls` is `git worktree list`
  - `gwtmv` is `git worktree move`
  - `gwtrm` is `git worktree remove`
- `gwta` takes the path as typed and leaves the shell where it was.
- Only `fzgwt` uses `_fzg_new_branch_row` and `_fzg_new_branch_rows`.
- `fzgwtrm` also uses `_fzg_main_checkout`.
- `fzgwtcd` and `fzgwtrm` do not depend on `fzgwt`.
- No test and no README line covers `fzgwt`.

## Decisions

- `gwta` is the shortcut for `git worktree add`; no new alias or function is added.
- `fzgwt` is deleted from `src/.zsh/git.zsh`.
  - `_fzg_new_branch_row` and `_fzg_new_branch_rows` go with it.
  - `_fzg_main_checkout` stays.
- `fzgwtcd` and `fzgwtrm` stay as they are.
- The work ships with no PR.
