# Agents ping me when they need me

## Facts

- Nothing pings me today: `src/.claude/settings.json` has no hooks and no notification channel.
- Claude sessions run side by side, each in its own tmux session, inside iTerm2.
- tmux flags a window that rings the bell (`monitor-bell on`).
- tmux drops the escape sequences iTerm2 uses for its own notifications (`allow-passthrough off`).
- Each attached tmux session has its own iTerm2 client, so its own tab or window.
- `osascript` is the only notifier installed.
  - A banner it posts cannot act on a click.
  - Tested: its banners show on this Mac.
- `terminal-notifier` is in Homebrew, bottled for this macOS, and installed as a trial.
  - Until macOS allows its notifications, it posts nothing and exits with an error.
  - Tested: clicking its banner ran a command that selected this tmux session's iTerm2 tab, found by the client's tty.
  - The first click makes macOS ask whether it may control iTerm2.
- A script can tell whether a session is on screen, from:
  - the frontmost app, through `lsappinfo`
  - the tty of iTerm2's current tab, compared with the tmux client's
  - whether Claude's pane is the one in view in its tmux window
  - Tested: it told this session's tab from another tab, both ways.
- What can name a stopped session in the banner:
  - the project directory
  - the git branch, which differs between worktrees of one project
  - the tmux session number, the only one always unique
  - Claude's title for the session, which repeats when one skill runs in parallel
  - the reason it stopped, which the hook receives from the harness
  - the last thing Claude said, only by reading the transcript file, whose format is no contract
- Agents run as:
  - interactive sessions
  - headless `claude -p` sessions, as `/review-bulk` launches them
  - subagents inside a session
- The Slack connector is attached and can send messages.
- Ways to ping:
  - the built-in `PushNotification` tool, fired by the agent's judgment
  - a `Notification` hook, fired by the harness
  - a Slack DM to myself
  - a push service, which needs an install and sends text to a third party
- The `Notification` hook, per the Claude Code docs:
  - `permission_prompt` fires once a permission prompt has waited a few seconds
  - `idle_prompt` fires about a minute after a turn ends, unless I typed or a background agent is still running
  - neither delay is documented as configurable
  - the command receives the session id, the working directory, the message and the notification type
  - it has no way to know whether I am looking at that session
  - whether it fires in `claude -p` is not documented
- Claude Code's own desktop notification, per the docs:
  - needs `allow-passthrough on` in tmux and the `iterm2` channel
  - sends nothing from a tmux window I am not viewing
- A skill can declare hooks in its frontmatter; they register when the skill is invoked and last the session.

## Decisions

1. The ping reaches me at the Mac, while I look at another window or app.
   1. NOTE: the phone is a later, second channel.
2. A ping means one thing: this session is stopped until I come back.
   - It covers:
     - a permission prompt
     - a question
     - finished work
   - An agent that keeps working never pings.
   - An agent that wants my opinion stops and asks.
3. Only the sessions I talk to directly ping.
   - A headless `claude -p` run or a subagent reports to its parent, and the parent pings when it stops.
4. The ping is a `Notification` hook in `src/.claude/settings.json`, always on, with no skill.
   - The harness detects a stopped session by itself, so no agent decides anything.
5. The ping shows up as a macOS notification banner, with no tmux signal.
6. Clicking the banner takes me to the session:
   - iTerm2 comes forward
   - the tab attached to that tmux session is selected
   - the tmux window and pane where Claude runs are selected
7. `terminal-notifier` posts the banner, as a new Homebrew dependency.
8. A session already on my screen does not ping.
   - It is on screen when all of these hold:
     - iTerm2 is the frontmost app
     - iTerm2's current tab is the one attached to that tmux session
     - Claude's pane is the one in view in its tmux window
   - If I walk away with that tab in front, nothing pings, until the phone channel exists.
9. The ping plays the default notification sound.
10. The banner has three lines:
    - the project, as the title
    - the git branch
    - the reason the session stopped, as the harness words it
11. The ping arrives after the harness's own delays, with no `Stop` hook.
    1. NOTE: pinging the moment a turn ends is a later addition, if the minute feels long.
12. A session with no iTerm2 tab still pings.
    - Outside tmux, the tab is found by Claude's own tty, and everything works the same.
    - In a detached tmux session:
      - the click only brings iTerm2 forward
      - the banner's second line names the tmux session to attach to, in place of the branch
13. Each session has one banner, replaced by its next ping.
    - A banner is not cleared when I answer the session.
14. The script is `src/.claude/ping.sh`, beside `statusline.sh`.
    - `settings.json` points the hook at `~/.claude/ping.sh`.
    - One script both posts the banner and handles the click.
15. `ping.sh` is verified two ways:
    - a suite in `tests/ping/` for its own decisions, with every external command faked
    - a manual checklist for what the Mac really does, run once at build time
16. The README's setup steps gain:
    1. Install `terminal-notifier`
    2. Send one test notification and allow it
    3. Click it and allow control of iTerm2
17. The hook listens to the notification types that mean a session is stopped:
    - a permission prompt
    - an idle prompt
    - a dialog an MCP server opens to ask me something
18. When the hook cannot ping, an `osascript` banner reports the error.
    - It says what is broken and how to fix it.
    - It never stands in for the ping.
    - The causes it covers:
      - `terminal-notifier` is missing
      - macOS has not allowed its notifications
19. It ships with no PR, as commits on `main`.

## The manual checklist

Not yet tested on this Mac:

- the hook fires on a permission prompt and on an idle prompt, with the documented delays
- a headless `claude -p` launched from inside a session does not ping
- the on-screen check, with:
  - another app in front while the session's tab is iTerm2's current one
  - another tmux window selected in the same tmux session
  - several iTerm2 windows open
- the click, from a detached tmux session and from outside tmux
- how visibly Claude Code shows an error from the hook
