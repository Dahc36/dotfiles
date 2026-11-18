fake_claude_pid=4242

# The fakes answer from files in the temp dir, which a scenario rewrites to leave the screen.
fake_session_on_screen() {
  local tmp_dir="$1"

  echo "com.googlecode.iterm2" > frontmost_app
  echo "/dev/ttys001" > current_tab_tty
  echo "/dev/ttys001" > session_client_ttys
  echo 1 > pane_in_view
  echo "shop-fix" > session_name
  echo "ttys001" > claude_tty
  echo 0 > terminal_notifier_status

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
  -)
    shift
    case "\$(cat)" in
      *"display notification"*) printf "%s\n" "\$@" > "$tmp_dir/error_banner" ;;
      *) echo "\$@" > "$tmp_dir/tab_selected_among_ttys" ;;
    esac
    ;;
  *) cat "$tmp_dir/current_tab_tty" ;;
esac
FAKE

  cat > bin/tmux <<FAKE
#!/bin/sh
case "\$1" in
  display-message)
    case "\$*" in
      *session_name*) cat "$tmp_dir/session_name" ;;
      *) cat "$tmp_dir/pane_in_view" ;;
    esac
    ;;
  list-clients) cat "$tmp_dir/session_client_ttys" ;;
  select-window | select-pane) echo "\$@" >> "$tmp_dir/tmux_selections" ;;
esac
FAKE

  # only Claude, the parent of the hook's shell, has a terminal
  cat > bin/ps <<FAKE
#!/bin/sh
claude_pid=$fake_claude_pid
case "\$2 \$4" in
  "tty= \$claude_pid") cat "$tmp_dir/claude_tty" ;;
  "tty= "*) echo "??" ;;
  "ppid= \$claude_pid") echo 1 ;;
  "ppid= "*) echo "\$claude_pid" ;;
esac
FAKE

  cat > bin/terminal-notifier <<FAKE
#!/bin/sh
status=\$(cat "$tmp_dir/terminal_notifier_status")
if [ "\$status" = 0 ]; then printf "%s %s\n" "\$@" > "$tmp_dir/banner"; fi
exit "\$status"
FAKE

  chmod +x bin/*
}

fake_session_status() {
  local tmp_dir="$1" status="$2"

  mkdir -p "$tmp_dir/.claude/sessions"
  echo "{\"status\": \"$status\"}" > "$tmp_dir/.claude/sessions/$fake_claude_pid.json"
}
