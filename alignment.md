# A session that is still working pings me

## Facts

- The `/review-bulk` session in `mobile-app` pinged while it was working.
  - It launches each `claude -p` session as a background Bash command, then ends its turn to wait for the exit.
- `ping.sh` stays quiet on an idle prompt from a session waiting on a background command it launched.
- Whether a headless `claude -p` session pings on its own is still untested.

## Decisions

1. The next `/review-bulk` run tests the headless `claude -p` sessions:
   - no ping mid-run means they are quiet
   - a ping mid-run is theirs, and gets its own alignment
2. It ships with no PR, as commits on `main`.
