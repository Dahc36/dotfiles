# A Rex action that lists the keyboard shortcuts

## Facts

- A shortcut gets its meaning from three places, the later winning over the earlier:
  - the built-in shortcuts Rex ships with
  - `src/.config/rex/init.lua`
  - the shortcuts recorded in Rex with Change Shortcut…
- The command palette shows one shortcut per action, even when the action has several.
- `rex keymap` lists the bindings of `init.lua` alone.
- `rex -C CLIENT actions` lists Rex's actions without their shortcuts.
- The Mac Actions page of the Rex docs is the only list of every built-in shortcut.
  - Rex ships no man page, and its app bundle holds no such list.
  - The page matches the actions of the installed Rex today.
- Neither the CLI nor Lua can read the built-in shortcuts or the ones recorded in Rex.
  - `rex.bindings()` returns the bindings of `init.lua` alone.
- Binding a shortcut that is already bound replaces the older binding, built-in or not.
- `rex.unbind` removes a binding of `init.lua` as well as a built-in one.
- `rex.bind` ignores the order of modifiers.
  - The docs page and the server both write them as `ctrl`, `alt`, `shift`, `cmd`.
- `rex keymap` lists a binding of `init.lua` that a later line replaced, beneath the one that replaced it.
- `rex keymap` leaves out a binding that `rex.unbind` removed.
- No built-in shortcut is a key sequence.
- The docs page gives a built-in shortcut without the arguments it passes.
  - `rex keymap` gives the arguments of the bindings of `init.lua`.
- The docs page lists the keys of copy mode among the built-in shortcuts, such as `h`, `v` and `y`.
  - Every copy mode action has "Copy Mode" in its title.
- A custom action can ask for typed text with `rex.ui.input`, or show a list to pick from with `rex.ui.pick`.
  - The list filters as you type.
  - A row has a title, a quieter subtitle, an icon and a short text at its far end.
  - A row can't be greyed out or coloured.
  - How the filter matches is not documented.
  - No documented call captures a key press.
- A custom action can run a command with `rex.exec`.
- `init.lua` holds only the iTerm2 key map today.
  - Some of its shortcuts, such as `cmd+left`, are also built-in.
- `scripts/link.bash` links each file under `src/` to the same path under the home folder.
- `require` looks for a file beside the `init.lua` link in `~/.config/rex/`, not beside the file it points to.
  - A file that isn't linked yet stops `init.lua` at the line that loads it.
  - `rex config check` still counts the bindings above that line.
- Nothing in `tests/` covers the Rex config.
- The README says nothing of Rex.
- The `rex` branch has commits of its own and no PR.

## Decisions

### What the action shows

- A list of shortcuts, one row per shortcut, with its action beside it.
  - An action with several shortcuts gets a row for each.
- Typing a shortcut or an action's title narrows the list.

### Which shortcuts are listed

- Every built-in shortcut on the docs page.
  - Copy mode's keys are listed like any other row.
  - A built-in shortcut that `init.lua` unbinds is still listed.
- Every binding of `init.lua` that `rex keymap` reports.
  - A binding that a later line replaced is still listed.
- Shortcuts recorded in Rex are left out, because nothing can read them.
- No row says that it was replaced or removed.

### How the list reads

- Rows of the same shortcut sit together.
  - Rows of `init.lua` come above the built-in one, the latest line first.
  - The top row of a shortcut is the one in effect.
- A row is laid out as:
  - title: the shortcut, then the action's title
  - subtitle: the action's name, as `rex.bind` takes it
    - A row of `init.lua` adds its arguments, as in `pane.send_key  key=ctrl+a`.
    - A built-in row has none to add.
  - far end: `built-in`, or `init.lua` with the line, such as `init.lua:4`

### Opening the list

- The action is "Keyboard Shortcuts…" in the command palette.
- No shortcut opens it.

### Picking a row

- Pressing `enter` on a row closes the list and does nothing else.

### Where the built-in shortcuts come from

- The action downloads the Mac Actions page each time the list opens.
- Nothing is kept in the dotfiles.
- Offline, the action fails with a message.

### Where the code lives

- The action lives in `src/.config/rex/keyboard_shortcuts.lua`.
- `init.lua` loads it on its last line, after the key map.
- `make link` links the new file, as it does every file under `src/`.

### Tests

- No automated test covers the action.
- When the docs page yields no shortcuts, the action shows no list and says so.

### README

- The README stays as it is.

### Shipping

- No PR.
- The work is committed on the `rex` branch.
