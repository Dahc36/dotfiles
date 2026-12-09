# Two kinds of passes in quality-hunt

## Facts

- The skill is `src/.claude/skills/quality-hunt/SKILL.md`.
  - `~/.claude/skills/quality-hunt/SKILL.md` is a symlink to it.
- Today the hunt has one kind of pass:
  1. The hunt lists candidates from the diff.
  2. A fresh subagent per candidate tries to kill it.
  3. A candidate survives only when its harm is shown as work someone will have to do.
- The skill says: "Neither the hunt nor its subagents read my principles."
- `aiprinciples code` prints the principles for code quality.
  - Among them, `comments-are-a-liability` and `testing`.
  - None speaks of turning off a check, such as a lint disable.
- `/quality-squash` reads the principles, and fixes a finding only on the grounds of a practice or a principle.
  - It runs only when the hunt wrote findings.
- In the hunt of PR #3375, every candidate was killed:
  - A comment written inside the hunted range counted as sparing the reader work.
  - The lint disables were listed as repetition, and killed since repetition costs nobody work.
  - The comments themselves were never listed as candidates.
  - A mistake the tests miss was named and dropped, since it was not work.
- In that hunt, the subagents' worktrees sat at `origin/main`, not at the hunted `HEAD`.
  - Some skipped running `tsc` or Jest because of it.
  - `/bug-hunt` has the same worktree step.
- The PR and Tamara's comments are in `fintual/design-system`.
- This repo is on `main`, and its skill changes shipped as direct commits.

## Decisions

### The principles pass

- The hunt gains a principles pass, next to the pass it has today.
- One fresh subagent looks for the breaks:
  - It reads the diff, with every changed file in full.
  - It reads every file printed by `aiprinciples code`.
  - It reports each place where the range breaks a principle.
  - It states the harm of each break, as the principle gives it.
- The hunt and the subagents that kill read no principle.
- The two lists meet before the kill step:
  1. The hunt starts the principles subagent.
  2. The hunt lists its own candidates while that subagent works.
  3. The hunt merges both lists: a place both suspect is one candidate, carrying both suspicions.
  4. Every candidate goes to its kill subagent, all in parallel.
- A finding is the same whichever list it came from: where it sits, the harm and what was checked.
  - It names no principle.

### The kill step

- Every candidate goes through the kill step the hunt has today:
  - It survives only when its harm is shown.
- A mistake is a harm of its own, next to the reader's work and the maintainer's:
  - It is shown as the edit someone will plausibly make, and what goes wrong when they do.
  - Only what fails when they make it spares it.
- What spares the work is weighed as the candidate was:
  - It kills the candidate when the person no longer does the work: a test, a type or a tool does it for them.
  - An explanation leaves the work: the reader holds the same conditions, and the maintainer keeps two places true.
    - The candidate survives, and its finding carries both harms.
  - Prose the range wrote can still kill, when it says what code cannot and repeats nothing.
- A harm a subagent finds outside its candidate is left, as today.

### Out of this work

- The worktrees.
- Turning off a check.
  - The lint disables Tamara flagged may pass the hunt again.

### Shipping

- No PR.
  - One commit to `SKILL.md`, on `main`.
  - Nothing is pushed.
