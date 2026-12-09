---
name: bug-squash
description: Close the findings of bug-findings.md, fixing each bug in a commit of its own, and leave in the file only the ones that need me. Only when I invoke it, or when another skill delegates to it; never on your own initiative.
argument-hint: '<commit the range begins at>'
---

Close the findings of `bug-findings.md`, at the root of the project, and leave in it only the ones that need me.

Each finding is a bug `/bug-hunt` found in a range of commits, proven or unsettled.

## The range

- It begins at `git merge-base $ARGUMENTS HEAD` and ends at `HEAD`.
- Its commits are `git log -p <beginning>..HEAD`.
- With no argument, say so and stop.

## Process

1. Stop and say so, touching nothing, if either holds:
   - there is no `bug-findings.md`
   - a tracked file has uncommitted changes
2. Give each finding to a fresh subagent that closes it, one at a time, since they share one working tree.
   - A finding whose ask has no answer yet is skipped.
   - A finding I answered is closed as the answer says.
3. After each subagent, check that `git status --porcelain` prints what it printed before it.
   - Otherwise stop and say so, touching nothing: the next subagent would build on what was left behind.
4. Then update `bug-findings.md`:
   - A closed finding is removed.
   - An ask is written into its finding, with everything the subagent reported.
   - When no finding is left, the file is removed.
5. End with how many findings were fixed, how many were refuted, and how many wait on me.

## Closing a finding

The subagent never asks me anything: what needs me is reported as an ask.

Whatever it reports, its commit is all it adds to the project:

- Before anything else, it notes what `git status --porcelain` prints.
- Whatever it will not commit, like a throwaway script and its output, goes in a temporary directory outside the project.
- Before reporting, it undoes whatever it changed and did not commit, until `git status --porcelain` prints the same again.

The subagent:

1. Looks, among the project's checks, for a case that already shows the behavior is right.
   - With one, the finding is refuted, and nothing is committed.
2. Reads the commits of the range, to know every fix already made and its reason.
3. Settles an unsettled finding, the way the finding says it can be.
4. Writes a case that fails while the bug is there, where the checks of that code live.
   - A check the project already runs by itself must reach it, so that the bug cannot come back unnoticed.
   - When no such check can, the case is a manual step of the PR, written under the PR in `alignment.md`.
     - NOTE: no check run by itself catches everything; the PR's manual steps cover the rest.
   - The evidence of a proven finding is where the case starts.
5. Runs the case alone, by name, or does the manual step:
   - When it fails, fixes the bug, until the case passes.
   - When it passes, the finding is refuted, and the case stays as the proof that the behavior is right.
6. Runs the project's existing checks that the change can make fail, and gets them passing.
7. Commits the case, and the fix when there is one, together, under a short headline that fits the project's convention.
   - Whatever my answer had it add goes in that commit too.
   - `bug-findings.md` is never committed.
8. Reports one of:
   - fixed, with the commit
   - refuted, with the case that shows it
   - an ask

## Asks

A finding becomes an ask when:

- neither a check the project runs by itself nor a manual step of the PR can reach the bug
  - It proposes the smallest addition to the project's testing or local setup that would.
- the project lacks the means to settle the finding
  - It proposes the smallest addition that would give them.
- the fix would undo a fix of the range
  - It names that commit, and gives the reason of each side.

Every ask carries the evidence I need to answer.

## Answers

Closing a finding as my answer says:

- A finding I said is no bug gets no fix.
  - What shows the behavior is meant is still added, so that a later hunt kills the candidate:
    - a case that passes on it, where a check the project runs by itself can reach it
    - otherwise, a comment where the code reads as a bug
