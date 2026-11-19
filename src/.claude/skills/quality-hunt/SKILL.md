---
name: quality-hunt
description: Hunt the quality problems of a range of commits, from a given commit up to HEAD, and write the ones that survive into quality-findings.md. Only when I invoke it, or when another skill delegates to it; never on your own initiative.
argument-hint: '<commit the range begins at>'
---

Hunt the quality problems of a range of commits and write the ones that survive into `quality-findings.md`.

The hunt fixes nothing and commits nothing.
Neither the hunt nor its subagents read my principles.

## The range

- It begins at `git merge-base $ARGUMENTS HEAD` and ends at `HEAD`.
- The diff is `git diff <beginning> HEAD`.
- Uncommitted changes are not hunted.
- With no argument, or when the range is empty, say so and stop.

## Quality problems

A quality problem is something in code or in documentation that:

- is hard to read or to maintain
- could be simpler
- invites a mistake

It counts only on lines the range touched.

It becomes a finding only once its harm is shown as work someone will have to do:

- a reader: jumping through files, holding several conditions in mind, knowing an unwritten convention
- a maintainer: touching several places, updating a parallel list, untangling logic

What costs nobody that work is left alone, however else it could be written.
A finding proposes no fix.

## Process

1. Read the diff, with every changed file in full.
2. List the candidates: each a suspicion and where it sits, with nothing settled yet.
3. Give each candidate to a fresh subagent that tries to kill it, all in parallel.
   - Each works in a git worktree of its own, at the hunted `HEAD`, so that the working tree is never touched.
4. Remove the worktrees.
5. Write the survivors into `quality-findings.md`, at the root of the project.
   - Each finding carries everything its subagent reported.
   - Findings already in the file stay.
   - With no survivors, nothing is written.
   - `.gitignore` is not touched.
6. End with how many findings were written.

## Killing a candidate

The subagent:

1. Sharpens the suspicion until the harm is work someone will have to do: who does it, and when.
2. Looks for whatever already spares them that work, wherever it is:
   - the code around it, with its callers
   - the repo's documentation
   - the repo's tooling
3. Reports one of:
   - killed: the harm could not be shown, or something already spares that work
   - survived: where it sits, the harm, and what was checked
