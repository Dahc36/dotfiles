# Alignment: a shortcut that renames the tab to the pane's directory

## Facts

- `src/.config/rex/init.lua` defines the actions `open_editor` and `open_editor_reuse_window`.
  - `cmd+e` and `cmd+shift+e` are bound to them.
  - Both read the directory of the focused pane with the terminal's `pwd` method.
  - `path_of` turns that report into a path only when it is a `file://` URL.
    - It drops the URL's host, so a directory on another machine passes too.
- The terminal's `pwd` method returns the directory a program in the pane last reported.
  - It is a `file://` URL when reported with OSC 7, and a plain path otherwise.
  - It is left out when nothing was reported.
  - A pane running vim or Claude Code reports the directory its shell had when the program started.
- `session.set_window_label` sets a tab's label.
  - An empty label restores Rex's default, such as `Window 89abcdef`.
- `session.view` lists each tab with its focused pane, so an action can find the tab that holds the focused pane.
- Rex's Rename Tab, Rename Pane and Rename Session have no default key.
- `cmd+r` is Rex's Refresh Sessions.
  - Rex documents it by title only.
- Rex's shortcut reference lists no default for `cmd+shift+r`.
  - Part of its View section could not be read.
- `fzgwtcd` names the tab it opens after the last component of the worktree's path.
- No test and no README line covers `init.lua`.

## Decisions

- The shortcut is a Rex key binding, not a zsh command.
- `init.lua` gains the action `rename_tab_to_directory`, titled "Rename Tab to Directory".
  - It renames the tab that holds the focused pane.
  - The new name is the last component of the directory the focused pane reports.
    - The home directory gives its plain name, like any other directory.
    - `/` gives `/`.
  - Any reported directory counts.
    - It may be on this machine or on another.
    - It may arrive as a `file://` URL or as a plain path.
  - It names the tab once; the tab does not follow a later `cd`.
  - When the pane reports no directory, it fails with a message and the tab keeps its name.
- `cmd+shift+r` is bound to `rename_tab_to_directory`.
- `cmd+r` stays Refresh Sessions.
- `open_editor`, `open_editor_reuse_window` and their keys stay as they are.
- The action is verified by hand in Rex, with no automated test.
  - In an ordinary directory.
  - At `/`.
  - In a pane that reports no directory.
  - One press before binding confirms the app does not already use `cmd+shift+r`.
- The work ships with no PR.
