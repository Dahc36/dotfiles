# The fakes answer from files in the temp dir, which a scenario rewrites to leave the screen.
fake_session_on_screen() {
  local tmp_dir="$1"

  echo "com.googlecode.iterm2" > frontmost_app
  echo "/dev/ttys001" > current_tab_tty
  echo "/dev/ttys001" > session_client_ttys
  echo 1 > pane_in_view

  mkdir bin

  cat > bin/lsappinfo <<FAKE
#!/bin/sh
case "\$1" in
  front) echo "ASN:0x0-0x1:" ;;
  info) echo "\"CFBundleIdentifier\"=\"\$(cat "$tmp_dir/frontmost_app")\"" ;;
esac
FAKE

  cat > bin/osascript <<FAKE
#!/bin/sh
case "\$1" in
  -) shift; echo "\$@" > "$tmp_dir/tab_selected_among_ttys" ;;
  *) cat "$tmp_dir/current_tab_tty" ;;
esac
FAKE

  cat > bin/tmux <<FAKE
#!/bin/sh
case "\$1" in
  display-message) cat "$tmp_dir/pane_in_view" ;;
  list-clients) cat "$tmp_dir/session_client_ttys" ;;
  select-window | select-pane) echo "\$@" >> "$tmp_dir/tmux_selections" ;;
esac
FAKE

  cat > bin/terminal-notifier <<FAKE
#!/bin/sh
printf "%s %s\n" "\$@" > "$tmp_dir/banner"
FAKE

  chmod +x bin/*
}
