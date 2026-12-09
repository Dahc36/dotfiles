# fzgwtcd opens a Rex tab

## Facts

- `fzgwtcd` is in `src/.zsh/git.zsh`; today it `cd`s into the picked worktree.
- Rex sets `$REX_BLOCK` in every terminal it opens.
- Rex also puts `rex` on the PATH of those terminals only; a fresh login shell lacks it.
- `rex window new LABEL -c DIR` opens a tab in a session.
  - The new tab becomes active by default.
  - `-s "$REX_BLOCK"` targets the session holding your pane.

## Decisions

- In a Rex terminal (`$REX_BLOCK` set), `fzgwtcd` opens a new tab on the picked worktree.
  - The tab goes in your session: `-s "$REX_BLOCK"`.
  - The tab is named after the worktree's directory.
  - The tab takes focus.
  - The shell you ran it from stays where it is.
- Outside Rex, `fzgwtcd` still `cd`s.
- A tab opens for every pick:
  - a worktree with the gear;
  - the worktree you stand in.
- When `rex window new` fails, `fzgwtcd` returns with rex's error and does not `cd`.
- The name `fzgwtcd` stays.
- The fzf prompt says what the pick will do:
  - `open worktree>` in Rex;
  - `cd worktree>` elsewhere.
- Ships with no PR, as a commit on `main`.
