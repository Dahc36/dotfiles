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

A quality problem is something in code or in documentation that:

- is hard to read or to maintain
- could be simpler
- invites a mistake

It counts only on lines the range touched.

A finding says whether its harm was there at the beginning of the range:

- The range caused it: the harm is not there at the beginning.
- The range only touched it: the harm is the same at the beginning.

It becomes a finding only once its harm is shown, as one of:

- a reader's work: jumping through files, holding several conditions in mind, knowing an unwritten convention
- a maintainer's work: touching several places, updating a parallel list, untangling logic
- a mistake: an edit the code invites, and what goes wrong when someone makes it
  - The code invites it when its shape makes the wrong edit look right, like a misleading name,
    a parallel list, or a test that claims more than it checks.
  - NOTE: a line no test would miss is not a mistake by itself, since nothing invites the edit.

What does nobody that harm is left alone, however else it could be written.
A finding proposes no fix.
It names no principle.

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
   - the harm, as the principle gives it

## Killing a candidate

The subagent:

1. Sharpens the suspicion until the harm is one of:
   - work someone will have to do: who does it, and when
   - a mistake: the edit the code invites, what invites it, and what goes wrong when someone makes it
2. Looks for whatever already spares them that harm, wherever it is:
   - the code around it, with its callers
   - the repo's documentation
   - the repo's tooling
3. Weighs what it found:
   - Work is spared when the person no longer does it: a test, a type or a tool does it for them.
   - A mistake is spared only by what fails when the edit is made.
   - An explanation leaves the work: the reader holds the same conditions, and the maintainer keeps two places true.
     - The candidate survives.
     - Its finding carries the reader's work and the maintainer's.
   - Prose the range wrote still spares the work when it says what code cannot and repeats nothing.
4. Reports one of:
   - killed: the harm could not be shown, or something already spares it
   - survived: where it sits, the harm, whether the harm was there at the beginning of the range, and what was checked
