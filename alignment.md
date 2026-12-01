# Tell fzgco and fzgrm apart

## Facts

- `fzgrm` lives in `src/.zsh/git.zsh`.
- `fzgrm` reports a failed fetch under the name `fzgprune`, which it no longer has.

## Decisions

- `fzgrm` reports a failed fetch under its own name, in a commit of its own.
- The work ships with no PR, as commits on `main`.
