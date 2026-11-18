# A session that is still working pings me

## Facts

- The `/review-bulk` session in `mobile-app` pinged while it was working.
  - It launches each `claude -p` session as a background Bash command, then ends its turn to wait for the exit.
  - A turn that ends raises an idle prompt about a minute later, and the hook pings on it.
- `ping.sh` stays quiet on an idle prompt from a session waiting on a background command it launched.
  - The scenarios in `tests/ping/` cover it with a faked session file.
  - No real session has shown it yet.
- Whether a headless `claude -p` session pings on its own is still untested.

## Decisions

1. One manual run verifies it, in a real session off screen that runs `sleep 180` in the background and ends its turn:
   - no ping arrives while it sleeps
   - one ping arrives about a minute after the session finally stops
2. The headless `claude -p` sessions stay out of this work.
   - The next `/review-bulk` run after the fix tests them:
     - no ping mid-run means they are quiet
     - a ping mid-run is theirs, and gets its own alignment
3. It ships with no PR, as commits on `main`.
