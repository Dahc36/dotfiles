# Tell fzgco and fzgrm apart

## Facts

- `fzgco` and `fzgrm` live in `src/.zsh/git.zsh`.
- Both show the same rows: branch, last commit date, PR state.
- Both pin the current branch as a header row that can't be picked.
- Both run fzf with its default prompt, no label and no colors of their own.
- The only difference on screen is the little that `--multi` adds to `fzgrm`.
- `fzgco` shows the list at once and fills the PR states later.
- `fzgrm` waits for GitHub before showing anything.
- `fzgrm` reports a failed fetch under the name `fzgprune`, which it no longer has.
- fzf is 0.74.4: prompt, header text, border labels and colors are all available.

## Decisions

- Each picker's prompt names its action:
  - `fzgco` shows `checkout> `.
  - `fzgrm` shows `delete> `.
- `fzgrm` alone turns red: its prompt, its pointer and its marks on tabbed rows.
- `fzgco` keeps the default fzf colors.
- `fzgrm` reports a failed fetch under its own name, in a commit of its own.
- `fzgcode` stays as it is.
- The work ships with no PR, as commits on `main`.
