# The bindings of `init.lua` in the list of keyboard shortcuts

## Facts

- The "Keyboard Shortcuts…" action of `src/.config/rex/keyboard_shortcuts.lua` lists the built-in shortcuts alone.
  - A row's far end reads `built-in`.
  - Rows of the same shortcut sit together.
- A shortcut gets its meaning from three places, the later winning over the earlier:
  - the built-in shortcuts Rex ships with
  - `src/.config/rex/init.lua`
  - the shortcuts recorded in Rex with Change Shortcut…
- `rex keymap` lists the bindings of `init.lua` alone.
  - `rex keymap --json` gives each binding's keys, action, arguments and source, such as `init.lua:4`.
  - A binding that a later line replaced is listed beneath the one that replaced it.
  - A binding that `rex.unbind` removed is left out.
- `rex -C CLIENT actions` lists Rex's actions without their shortcuts.
- Binding a shortcut that is already bound replaces the older binding, built-in or not.
- `rex.bind` ignores the order of modifiers.
  - The docs page and the server both write them as `ctrl`, `alt`, `shift`, `cmd`.
- No built-in shortcut is a key sequence.
- Some shortcuts of `init.lua`, such as `cmd+left`, are also built-in.
- A custom action can run a command with `rex.exec`.
- A row of the list can't be greyed out or coloured.

## Decisions

### Which shortcuts are listed

- Every binding of `init.lua` that `rex keymap` reports joins the built-in shortcuts.
  - A binding that a later line replaced is still listed.
- A built-in shortcut that `init.lua` replaces or unbinds is still listed.
- Shortcuts recorded in Rex are left out, because nothing can read them.
- No row says that it was replaced or removed.

### How the list reads

- Rows of `init.lua` come above the built-in ones of the same shortcut, the latest line first.
  - The top row of a shortcut is the one in effect.
- A row of `init.lua` is laid out as:
  - title: the shortcut, then the action's title
  - subtitle: the action's name, then its arguments, as in `pane.send_key  key=ctrl+a`
  - far end: `init.lua` with the line, such as `init.lua:4`

### Tests

- No automated test covers the action.

### README

- The README stays as it is.

### Shipping

- No PR.
- The work is committed on the `rex` branch.
