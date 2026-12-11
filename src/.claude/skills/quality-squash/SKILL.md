---
name: quality-squash
description: Close the findings of quality-findings.md, fixing each in a commit of its own on the grounds of a practice of the project or one of my principles, and leave in the file only the ones that need me. Only when I invoke it, or when another skill delegates to it; never on your own initiative.
argument-hint: '<commit the range begins at>'
---

Close the findings of `quality-findings.md`, at the root of the project, and leave in it only the ones that need me.

Each finding is a quality problem `/quality-hunt` found in a range of commits: where it sits and its harm, with no fix proposed.

## The range

- It begins at `git merge-base $ARGUMENTS HEAD` and ends at `HEAD`.
- Its commits are `git log -p <beginning>..HEAD`.
- With no argument, say so and stop.

## Process

1. Stop and say so, touching nothing, if either holds:
   - there is no `quality-findings.md`
   - a tracked file has uncommitted changes
2. Give the findings to one fresh subagent that groups them.
3. Give each finding to a fresh subagent that closes it, one at a time, since they share one working tree.
   - A finding whose ask has no answer yet is skipped.
   - A finding I answered is closed as the answer says.
4. After each subagent, check that `git status --porcelain` prints what it printed before it.
   - Otherwise stop and say so, touching nothing: the next subagent would build on what was left behind.
5. Then update `quality-findings.md`:
   - A closed finding is removed.
   - An ask is written into its finding, with everything the subagent reported.
   - When no finding is left, the file is removed.
6. End with how many findings were fixed, how many were dropped, and how many wait on me.

## Grounds

A fix is made only on grounds that state it plainly:

- a practice of the project: what it states in its documentation or enforces with its tooling
  - A convention the code only follows is evidence for a proposal, never grounds for a fix.
- a principle: one of the files printed by `aiprinciples code prose`

Never bend a practice or a principle to fit.

## Grouping the findings

Findings one structure brings are closed as one, since fixing each alone leaves the structure to bring the next.

The subagent fixes nothing and commits nothing.
It leaves out every finding that carries an ask or an answer, since those are mine to settle.

The subagent:

1. Reads every finding, with the code each sits in.
2. Reads the commits of the range, to know every fix already made and its reason.
3. Looks for a structure that brings several harms:
   - the harms of several findings
   - the harm of a finding and the harm a fix of the range closed, when the finding sits on lines that fix wrote
     - NOTE: that fix did not hold.
   - A structure brings them when one change to it would spare each.
   - Findings that only look alike, or sit close, stay apart.
4. Rewrites each group in `quality-findings.md` as one finding:
   - the structure, and where it sits
   - each finding it replaces, whole
   - each fix of the range it takes in, with the harm it closed
5. Reports the groups it made.

## Closing a finding

The subagent never asks me anything: what needs me is reported as an ask.

Whatever it reports, what it commits is all it adds to the project:

- Before anything else, it notes what `git status --porcelain` prints.
- Whatever it will not commit goes in a temporary directory outside the project.
- Before reporting, it undoes whatever it changed and did not commit, until `git status --porcelain` prints the same again.

The subagent:

1. Reads the commits of the range, to know every fix already made and its reason.
2. Reads every practice and every principle.
3. Drops the finding, committing nothing, when either holds:
   - the problem is no longer there
   - a practice or a principle says to leave it
4. Makes the fix that a practice or a principle states.
   - The fix makes whole the promise the finding touches, not only the edit the finding names.
   - It is the check the project gives that kind of promise.
   - The fix spares the harm the finding names, as the hunt weighs it:
     - A mistake is spared only by what fails when the edit is made.
     - An explanation spares neither a mistake nor the work.
     - When nothing but an explanation would, the finding is an ask.
   - A grouped finding is fixed at its structure, and the fix spares every harm it carries.
     - A fix of the range it takes in goes when the structure no longer needs it.
5. Reads its own diff against every practice and every principle, and fixes what it breaks.
   - When the fix cannot be made without breaking one, the finding is an ask.
6. Runs the project's existing checks that the change can make fail, and gets them passing.
7. Commits the fix under a short headline that fits the project's convention.
   - `quality-findings.md` is never committed.
8. Reports one of:
   - fixed, with the commit and its grounds
   - dropped, with the reason
   - an ask

## Asks

A finding becomes an ask when:

- no practice and no principle states its fix plainly
  - It proposes one that would.
- its fix is to add a practice or a principle
  - It proposes that one.
- its fix would break a practice or a principle
  - It names both, and gives the reason of each side.
- the fix would bring back a harm a fix of the range closed
  - It names that commit, and gives the reason of each side.
- its harm was there at the beginning of the range
  - It proposes the fix, and whether it fits the range or belongs in a change of its own.
- its fix changes code the range never touched
  - It proposes the fix, and whether it fits the range or belongs in a change of its own.

A proposal is the exact text and its home:

- a principle in `aiprinciples --dir`, tagged `code` or `prose`, when the idea holds in any project
  - NOTE: it names nothing of this project.
- a practice where the project already documents its conventions, when it is the project's own

Every ask carries the evidence I need to answer.

## Answers

Closing a finding as my answer says:

- What I accepted is written following every file printed by `aiprinciples prose`.
- An accepted practice goes in the fix's commit.
- An accepted principle is committed alone, in the repo that holds it, under a short headline.
  - It is never pushed.
- A finding I said to leave gets no fix.
- A practice or a principle is written only when my answer accepted it.
  - When I left a finding or ruled out a kind of fix, it stays an ask, proposing the practice or the
    principle that would stop a later squash from fixing it again.
