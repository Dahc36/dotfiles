---
name: quality-hunt
description: Hunt the quality problems of a range of commits, from a given commit up to HEAD, and write the ones that survive into quality-findings.md. Only when I invoke it, or when another skill delegates to it; never on your own initiative.
argument-hint: '<commit the range begins at>'
---

Hunt the quality problems of a range of commits and write the ones that survive into `quality-findings.md`.

The hunt fixes nothing and commits nothing.
The hunt reads none of my principles, and neither do the subagents that kill.

## The range

- It begins at `git merge-base $ARGUMENTS HEAD` and ends at `HEAD`.
- The diff is `git diff <beginning> HEAD`.
- Uncommitted changes are not hunted.
- `alignment.md` is not hunted: `/align` writes it as the work's plan, and it is removed once the work is built.
- With no argument, or when the range is empty, say so and stop.

## Quality problems

A quality problem is code or documentation that, as it is, will be hard to understand, follow or maintain.

The hunt prevents bad code; it does not improve fine code.
It counts only on lines the range touched.

It becomes a finding only once both are shown:

- its harm, as one of:
  - a reader's work: jumping through files, holding several conditions in mind, knowing an unwritten convention
  - a maintainer's work: touching several places, updating a parallel list, untangling logic
- a better version, as evidence that one exists

What does nobody that harm is left alone, however else it could be written.
A finding names no principle.

## Process

1. Start the principles subagent.
2. While it works, read the diff, with every changed file in full.
3. List the hunt's own candidates: each a suspicion and where it sits, with nothing settled yet.
4. Merge them with the breaks the principles subagent reported.
   - A place both suspect is one candidate, carrying both suspicions.
5. Give each candidate to a fresh subagent that tries to kill it, all in parallel.
   - Each works in a git worktree of its own, at the hunted `HEAD`, so that the working tree is never touched.
6. Remove the worktrees.
7. Write the survivors into `quality-findings.md`, at the root of the project.
   - Each finding carries everything its subagent reported.
   - Findings already in the file stay.
   - With no survivors, nothing is written.
   - `.gitignore` is not touched.
8. End with how many findings were written.

## The principles subagent

One fresh subagent:

1. Reads the diff, with every changed file in full.
2. Reads every file printed by `aiprinciples code`.
3. Reports each place where the range breaks a principle:
   - where it sits
   - the harm, as a reader's work or a maintainer's work
   - NOTE: a break with neither is not reported.

## Killing a candidate

The subagent:

1. Sharpens the suspicion until the harm is work someone will have to do: who does it, and when.
   - Work that waits on an event counts by whether anyone has to choose the event:
     - It counts when the code will meet the event with nobody choosing it, like a dependency upgrade.
     - It does not count when the event takes a decision nobody has made, like moving a folder.
2. Looks for the same harm at the beginning of the range.
   - A harm the range made worse counts for the part the range added.
3. Looks for whatever already spares them that harm, wherever it is:
   - the code around it, with its callers
   - the repo's documentation
   - the repo's tooling
4. Weighs what it found:
   - Work is spared when the person no longer does it: a test, a type or a tool does it for them.
   - An explanation leaves the work: the reader holds the same conditions, and the maintainer keeps two places true.
     - Its finding carries the reader's work and the maintainer's.
   - Prose the range wrote still spares the work when it says what code cannot and repeats nothing.
5. Looks for a better version: one that spares the work without bringing other work.
6. Reports one of:
   - killed, when any of these holds:
     - the harm could not be shown
     - the harm is the same at the beginning of the range
     - something already spares it
     - there is no better version
   - survived: where it sits, the harm, the better version, and what was checked
