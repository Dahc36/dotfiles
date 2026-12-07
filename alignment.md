# Alignment: a shortcut that opens the pane's directory in the VS Code window used last

## Facts

- `src/.config/rex/init.lua` defines the action `open_editor`, titled "Open Editor Here".
  - `cmd+e` is bound to it.
  - It runs `/usr/local/bin/code .` in the directory the focused pane reports.
  - It fails with a message when the pane reports no local directory.
- `code --reuse-window` opens a folder in the VS Code window used last.
  - The folder replaces the one that window had, so the window reloads.
- `code` brings VS Code to the front.
- `init.lua` binds no key other than `cmd+e`.
- `cmd+shift+e` was not found among the Rex app's shortcuts.
  - The app's default keymap could not be read in full.
- Rex emits no event when the app changes the session it shows.
  - `active_window_changed` fires only when a session's active tab becomes another tab.
- No test and no README line covers `init.lua`.

## Decisions

- VS Code does not follow Rex automatically.
- `init.lua` gains the action `open_editor_reuse_window`, titled "Open Editor Here, Reusing Window".
  - It runs `code --reuse-window .` in the directory the focused pane reports.
  - It opens that directory as it is, not the git root.
  - Keyboard focus goes to VS Code.
- `cmd+shift+e` is bound to `open_editor_reuse_window`.
  - One press at build time confirms the app does not already use the key.
- `open_editor` and `cmd+e` stay as they are.
- No feature request goes to the Rex authors.
- The work ships with no PR.
