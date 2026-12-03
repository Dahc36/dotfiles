-- Rex config, migrated from ~/.tmux.conf and iTerm2 (profile "Default").

-- tmux (prefix ctrl+b)
rex.bind("ctrl+b>shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+b>shift+5", "pane.split", { direction = "right" })
rex.bind("ctrl+b>c", "client.tab.new")
-- ctrl+b starts a sequence, so press it twice to send it to the program.
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- iTerm2, profile "Default" key map (hex codes of one key)
rex.bind("cmd+backspace", "pane.send_key", { key = "ctrl+u" })
rex.bind("alt+backspace", "pane.send_key", { key = "alt+backspace" })
rex.bind("cmd+left", "pane.send_key", { key = "ctrl+a" })
rex.bind("cmd+right", "pane.send_key", { key = "ctrl+e" })
rex.bind("delete", "pane.send_key", { key = "ctrl+d" })
