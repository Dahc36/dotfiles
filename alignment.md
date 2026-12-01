# Alignment: clean up left-behind links

## Facts

- `link` creates absolute symlinks: `$HOME/<path>` points to `<repo>/src/<path>`
- `remove` deletes the `src/` file and its `$HOME` link, only on the machine it runs on
- Another machine receives the removal through `git pull`, and its `$HOME` link stays, dangling
- `link` and `check` walk `src/` only, so they never see a link whose file is gone
- Nothing records which links were created
- Every script refuses to run when `$PWD` has no `src/`
- The repo has no pull requests and no merge commits: every commit so far went straight to `main`
- `remove` leaves the emptied `$HOME` directory behind
  - this machine has two: `~/.claude/skills/decide` and `~/.claude/skills/decide-fix`
- This machine has no dangling link into `src/` today
- There are two ways to find the links:
  - scan `$HOME` for symlinks pointing into `src/`, which takes seconds on this machine
  - ask git history which paths left `src/`, which is instant

## Decisions

- A left-behind link is a symlink under `$HOME` that points into `<repo>/src/` and whose target is gone
  - live links into `src/` are left alone, even at a path that does not mirror `src/`
  - broken links pointing anywhere else are left alone
  - real files and directories are left alone
- Left-behind links are found by scanning `$HOME`, not through git history
  - macOS denies the scan some protected folders, and those errors are silenced
- The cleanup is a command of its own, `make clean`, backed by `scripts/clean.bash`
  - `link` and `check` stay as they are
- `clean` deletes a left-behind link, without backing it up
- `clean` deletes right away, with no dry run and no confirmation
- The scan skips the repo directory, so `backup/` is never touched
- After deleting a link, `clean` removes the parent directories it emptied, stopping at `$HOME`
- `clean` prints one line per deleted link: `unlinked` and the `~` path
  - pruned directories get no line
  - there is no colour
  - when the scan finds nothing, it prints `Nothing to clean`
- `remove` is deleted: its script, its `make` target, its tests and its README line
  - a file stops being tracked by deleting it from `src/` and running `make clean`
- The README changes in two places:
  - in Commands, the `make remove` line becomes: `make clean` deletes every `$HOME` symlink whose `src/` file is gone
  - a new section, "Stop tracking a file", follows "What `link` does with each file":
    1. Delete it from `src/`
    2. Run `make clean`
       1. NOTE: on another computer, run it after pulling the deletion
- The two empty directories already on this machine are outside the work, removed once by hand
- `tests/clean/` holds one file per scenario:
  - `dotfile_root`: a left-behind link at the top of `$HOME` is deleted and its line printed
    - `$HOME` survives when the link was the only thing in it
  - `dotfile_nested`: a left-behind link in a nested directory is deleted
  - `directory_emptied`: every directory the deleted link emptied is removed, all the way up
  - `directory_shared`: pruning stops at the first directory that still holds something
  - `link_live`: a link into `src/` whose target exists is left alone
  - `link_elsewhere`: a broken link pointing outside `src/` is left alone
  - `home_not_ours`: a real file in `$HOME` is left alone
  - `backup_link`: a left-behind link inside the repo's `backup/` is left alone
  - `nothing_left_behind`: with nothing to delete, it prints `Nothing to clean`
- The work ships with no PR: its commits land on `main`
