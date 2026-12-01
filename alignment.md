# Alignment: clean up left-behind links

## Facts

- `make clean` deletes every `$HOME` symlink whose `src/` file is gone, and removes the directories it emptied
- `remove` deletes the `src/` file and its `$HOME` link, only on the machine it runs on
  - another machine receives the removal through `git pull`, and its `$HOME` link stays, dangling
- `remove` leaves the emptied `$HOME` directory behind
  - this machine has two: `~/.claude/skills/decide` and `~/.claude/skills/decide-fix`

## Decisions

- `remove` is deleted: its script, its `make` target, its tests and its README line
  - a file stops being tracked by deleting it from `src/` and running `make clean`
- The README changes in two places:
  - in Commands, the `make remove` line becomes: `make clean` deletes every `$HOME` symlink whose `src/` file is gone
  - a new section, "Stop tracking a file", follows "What `link` does with each file":
    1. Delete it from `src/`
    2. Run `make clean`
       1. NOTE: on another computer, run it after pulling the deletion
- The two empty directories already on this machine are outside the work, removed once by hand
- The work ships with no PR: its commits land on `main`
