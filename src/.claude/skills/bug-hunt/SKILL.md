---
name: bug-hunt
description: Hunt the bugs of a range of commits, from a given commit up to HEAD, and write the ones that survive into bug-findings.md. Only when I invoke it, or when another skill delegates to it; never on your own initiative.
argument-hint: '<commit the range begins at>'
---

Hunt the bugs of a range of commits and write the ones that survive into `bug-findings.md`.

The hunt fixes nothing and commits nothing.

## The range

- It begins at `git merge-base $ARGUMENTS HEAD` and ends at `HEAD`.
- The diff is `git diff <beginning> HEAD`.
- Uncommitted changes are not hunted.
- With no argument, or when the range is empty, say so and stop.

## The stated intent

It is `alignment.md`, at the root of the project: the facts and the decisions agreed for the work, written by `/align`.

- A commit that builds part of the work removes that part from it.
- The intent is the file as git has it where the range begins.
  - When it is not there yet, it is the file as first committed inside the range.
  - With neither, there is no stated intent.

## Bugs

A bug is either:

1. Behavior that hurts or could hurt someone once shipped.
   - The test is the potential to hurt, whoever it reaches:
     - a user: wrong data on screen, something that worked and no longer does
     - the business: a wrong amount stored, sent or charged
     - the team: an error, a page, a broken job
     - nobody yet: a wrong branch nothing reaches, a flag that does nothing
   - It counts wherever the range causes it, on lines the range touched or not.
2. Contradicting behavior:
   - code that contradicts a decision of the stated intent
   - work the range removed from `alignment.md` without building it
   - parts of the range that disagree with each other

## Process

1. Read the stated intent, then the diff, with every changed file in full.
2. List the candidates: each a suspicion and where it sits, with nothing settled yet.
3. Give each candidate to a fresh subagent that tries to kill it, all in parallel.
   - Each works in a git worktree of its own, at the hunted `HEAD`, so that the working tree is never touched.
4. Remove the worktrees.
5. Write the survivors into `bug-findings.md`, at the root of the project.
   - Each finding says whether it is proven or unsettled, and carries everything its subagent reported.
   - Findings already in the file stay.
   - With no survivors, nothing is written.
   - `.gitignore` is not touched.
6. End with how many findings were written, and how many of them are unsettled.

## Killing a candidate

The subagent:

1. Sharpens the suspicion until it has a mechanism: the input, the path and the wrong outcome.
2. Settles it, wherever the answer is:
   - the code path read end to end, with callers and data shapes
   - a dependency's installed source, docs, changelog and issue tracker
   - an experiment, when reading is not enough:
     - a new test case, when the project's tests can show the bug, written where the tests of that code live and run alone by name
     - otherwise, a throwaway script
   - NOTE: the project's existing checks are never run: a hunt looks for what they miss.
3. Reports one of:
   - killed: the behavior is right, or no mechanism was found
   - proven: the failing input, the wrong outcome, and the evidence in a form that can be rerun
     - A test case or a script goes in full, with its command and its output, since the worktree is gone afterwards.
   - unsettled: the answer sits behind something out of its reach
     - It says what was checked and what would settle it.
4. Adds the consequence to a survivor: who notices and how, or for a latent one, when it would start to.
