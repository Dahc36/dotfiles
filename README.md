# dotfiles

Dotfiles to keep track of, in `src/`, mirroring their path in `$HOME`.

AI principles live in `principles/`, are read through `aiprinciples`, and are not linked.

## Setup

1. Install [Homebrew](https://brew.sh/)
   1. NOTE: if already installed, run `brew upgrade` instead
2. Install [fzf](https://github.com/junegunn/fzf)
3. Install [ripgrep](https://github.com/burntsushi/ripgrep)
4. Install [terminal-notifier](https://github.com/julienXX/terminal-notifier)
5. Run `make check` and read what it would do
6. Run `make link`

## Commands

From the repo root:

- `make link` symlinks every file in `src/` into `$HOME`
- `make check` shows what `make link` would do, touching nothing
- `make diff` shows what `make link` would change in a `$HOME` file
- `make pull` copies a `$HOME` file over its tracked copy
- `make add` picks a `$HOME` file with `fzpath`, moves it into `src/` and symlinks it back
- `make clean` deletes every `$HOME` symlink whose `src/` file is gone
- `make restore` puts a backup's files back into `$HOME`, picked with `fzf`
- `make test` runs the test suite

## What `link` does with each file

One line per file that needs action: an outcome and the `$HOME` path.

| outcome      | found at the target            | what `link` does                 |
| ------------ | ------------------------------ | -------------------------------- |
| `unchanged`  | a symlink to `src/`            | nothing, and prints nothing      |
| `added`      | nothing                        | creates the symlink              |
| `adopted`    | a file with identical contents | removes it, creates the symlink  |
| `replaced`   | a file with different contents | backs it up, creates the symlink |
| `redirected` | a symlink pointing elsewhere   | backs it up, creates the symlink |
| `repaired`   | a broken symlink               | backs it up, creates the symlink |
| `skipped`    | a directory                    | nothing                          |
| `ignored`    | a `.DS_Store` in `src/`        | nothing                          |
| `refused`    | the `src/` file itself         | nothing                          |

When every file is `unchanged` or `ignored`, the run ends with `Everything is linked`.

Backups go to `backup/<timestamp>/`, printed at the end of the run.

Two outcomes need you:

1. `skipped`: move the directory out of the way, then run `make link` again
2. `refused`: remove the tracked directory from `src/`, then run `make link` again
   1. NOTE: it means a directory got tracked, and its files now resolve to themselves

## Stop tracking a file

1. Delete it from `src/`
2. Run `make clean`
   1. NOTE: on another computer, run it after pulling the deletion

## Gotchas

`restore` leaves `src/` alone, so the next `make link` backs the restored file up again
and re-links the repo's version. To keep it:

1. Remove it from `src/`
2. Run `make check` and confirm it no longer shows
