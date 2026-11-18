# A session that is still working pings me

## Facts

- The `/review-bulk` session in `mobile-app` pinged while it was working.
  - It launches each `claude -p` session as a background Bash command, then ends its turn to wait for the exit.
  - A turn that ends raises an idle prompt about a minute later, and the hook pings on it.
  - Each wait outlasted that minute:
    - the `/review` wait, from 12:11 to 12:20
    - the `/review-draft` wait, from 12:20 on
  - Those banners have left Notification Center, so the idle prompt is inferred from the timing.
    - Every ping banner still there says `Claude is waiting for your input`, the idle prompt's message.
- The rule agreed when the ping was built: an agent that keeps working never pings.
- An idle prompt holds off while a background agent runs, per the docs.
  - A background Bash command does not hold it off, as this session shows.
- The hook's input carries the session id, the working directory, the message and the notification type.
  - Nothing in it says a background command is running.
- Claude Code keeps `~/.claude/sessions/<pid>.json` for each running session, with a `status`:
  - `busy` during a turn
  - `idle` after a turn ends with nothing running
  - `shell` after a turn ends with a background command still running
  - The file is not documented.
  - The `/review-bulk` session reads `shell` while it waits.
  - The hook's parent process is that session, so the hook can find its file.
- Whether a headless `claude -p` session pings on its own is still untested.
- The README covers only the ping's setup, which this does not change.

## Decisions

1. A session waiting on a background command it launched is still working, and never pings.
   - It holds for every session, with nothing specific to `/review-bulk`.
   - A session whose background command hangs stays silent until I look at it.
2. `ping.sh` reads the session's `status` from `~/.claude/sessions/<pid>.json`, and stays quiet when it is `shell`.
   - It pings as it does today when it cannot tell:
     - the file is missing
     - the field is missing
     - the value is one it does not know
3. Only the idle prompt goes quiet for a `shell` status.
   - A permission prompt or an MCP dialog always pings, since the session is blocked on me.
4. It is verified two ways, as the rest of the ping is:
   - scenarios in `tests/ping/` with a faked session file:
     - an idle prompt with `shell` stays quiet
     - an idle prompt with `idle` pings
     - a permission prompt with `shell` pings
     - a missing file pings
   - one manual run, in a real session off screen that runs `sleep 180` in the background and ends its turn:
     - no ping arrives while it sleeps
     - one ping arrives about a minute after the session finally stops
5. The headless `claude -p` sessions stay out of this work.
   - The next `/review-bulk` run after the fix tests them:
     - no ping mid-run means they are quiet
     - a ping mid-run is theirs, and gets its own alignment
6. It ships with no PR, as commits on `main`.
