---
name: align-commit
description: Build the next reasonable commit of the work agreed in alignment.md, then remove what was done from alignment.md. Only when I invoke it, or when another skill delegates to it; never on your own initiative.
---

Build one commit's worth of the work agreed in `alignment.md`, so that each call leaves less pending.

`alignment.md` is the output of `/align`: a short list of facts and agreed decisions.
The pending work is the gap between what it says and what the code does.
Do not reopen the decisions in it.

Its last decision, how the work ships, is pending work this skill never builds.

- When no decision says how the work ships, it ships with no PR.
- When it lists several PRs, build for one alone:
  - the one the caller names
  - with none named, the first with work pending

## Scope

- `alignment.md` is always the one at the root of the opened project.
  - If there is none, say so and stop.
- Say that the build is done and stop when either holds:
  - the shipping decision is the only pending work
  - the PR the caller names has no work pending
- The working tree must be clean.
  - Uncommitted changes, staged or unstaged, are unexpected: say so and stop without touching them.
- Work on exactly one commit: a coherent, reviewable change that stands on its own, with the code passing checks afterwards.
  - Prefer foundations other steps depend on, then the smallest step that closes a whole item.
  - Leave the rest for the next call.
- Aim for a working implementation and commit it.

## Decisions

Facts you can look up, look up.

When the step needs a decision `alignment.md` does not settle, read every file printed by `aiprinciples implementation`, which may print none.

- When a principle states the choice plainly, take it and go on.
  - Never bend a principle to fit.
- Otherwise ask me, one question at a time, with a proposal:
  - what you would implement
  - the principle that would have settled it, tagged `implementation`, as the exact text of either:
    - a new file in `aiprinciples --dir`
    - a change to an existing one
  - NOTE: a principle holds in any repo, and names nothing of this one.

On my answer:

1. Write an accepted principle following every file printed by `aiprinciples prose`.
   - Commit it alone, in the repo that holds it, under a short headline.
   - Never push it.
2. Record an answer that leaves no principle in `alignment.md`, as a decision.
3. Go on.

When you cannot ask me, as a subagent cannot:

1. Put the working tree back as you found it.
2. Stop, and report the question, what was found, and the proposal.

## Process

1. Check `git status`, and stop if the working tree is not clean.
2. Read `alignment.md` and the relevant code to tell what is already done from what is pending.
3. Choose the next commit and state it in one line before starting.
4. Implement the step, editing the code directly and following the project's existing conventions.
5. Find the project's existing checks (tests, type checker, linter) from its config, run the relevant ones and get them passing.
6. Update `alignment.md`:
   - Remove every fact and decision that only concerned the work now done.
     - The code is the record of it from here on.
   - Keep facts and decisions that still matter for the remaining work, reworded if the done work changes how they read.
   - When the work ships as a PR, keep what the PR's description needs, nested under the PR it belongs to in the shipping decision:
     - why the change exists
     - the decisions the diff does not explain by itself, with their reason
     - the manual verification steps
   - Add nothing about progress: no done sections, checkmarks, changelog or notes about this step.
     - The file must read as if the done work had never been pending.
   - Follow-ups listed for other PRs or branches are pending work too.
     - They stay, with the facts they need, until done or moved somewhere else.
7. Commit the step and `alignment.md` together, under a short headline that fits the repo's convention.
   - If the commit fails, say so and stop.
8. End by stating that the commit is done.
