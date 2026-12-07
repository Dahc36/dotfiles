---
name: pr-test
description: Run the manual verification steps of the current branch's open PR, and put their evidence after them in the PR body. Only when I invoke it, or when another skill delegates to it; never on your own initiative.
---

Run the manual verification steps of the current branch's open PR, and put their evidence after them in the PR body.

Steps that do not reach what they verify are corrected there too.

A step whose result is not the expected one becomes a finding in `bug-findings.md` instead.

## Process

1. Look for the open PR of the branch with `gh pr view`.
2. Stop and say so, touching nothing, if any of these holds:
   - the branch has no open PR
   - the PR body has no manual steps
   - `HEAD` is not the PR's head commit
   - a tracked file has uncommitted changes
3. Give the steps to a fresh subagent that runs them all, in order, since a step builds on the ones before it.
4. Settle the asks it reports, when there are any.
5. Update the steps if necessary, changing nothing else:
   - A step the subagent corrected is written as it ran it.
6. Add the evidence into the PR body, changing nothing else:
   - Evidence goes in one block after the last step, never inside a step.
   - It is ordered as the steps are, under a heading for each thing it shows.
   - Evidence shows only what changed.
     - A step that sets up the state of a later one gets none.
     - A step that lands on what the change leaves as it was gets none.
   - Evidence that another piece already shows is left out.
     - A command's output is left out when the images it took are shown.
   - Images of one page at several widths sit in a table with a column for each width.
   - Images of pages compared, such as before and after, sit in a table with a column for each page.
     - Each width is a row.
   - An image or a video is referenced by the path of its file.
7. Post the body from a file outside the project: `gh pr edit --body-file <file>`, with one `--attach <file>` per image or video.
   - NOTE: `gh` uploads each one and points its reference at the upload.
8. Write each step whose result was not the expected one into `bug-findings.md`, at the root of the project.
   - It is a proven finding, and carries everything the subagent reported.
   - Findings already in the file stay.
   - `.gitignore` is not touched.
9. End with how many steps became findings, and the PR URL.

## Running the steps

The subagent never asks me anything: what needs me is reported as an ask.

It leaves the project as it found it:

- Before anything else, it notes what `git status --porcelain` prints.
- Whatever it captures goes in a temporary directory outside the project.
- Before reporting, it stops whatever it started and undoes whatever it changed, until `git status --porcelain` prints the same again.

The subagent:

1. Reads how the project says to run what the steps need: its documentation, its scripts and its configuration.
2. Runs each step as written, going to the place it names and acting on the control it names.
   - When the steps as written do not reach what they verify, it corrects them and runs them corrected:
     - a step that is missing is added
     - a place or a control is named as the project names it
   - A correction changes how a result is reached, never the result expected.
3. Captures the result of each step, in whatever form shows it:
   - a command's output: text
   - a static look: an image
   - motion or a sequence: a video
4. Reports the asks alone, when it has any.
5. Otherwise, reports the steps as it ran them, with one of these for each:
   - as expected, with the evidence
   - not as expected, with the expected result, the result seen, and how it was run, so that it can be rerun
   - not run, with the step that kept it from running

## Asks

A step becomes an ask when the project lacks the instructions or the tools to run it.

- It proposes the smallest addition to the project's documentation or local setup that would give them, as the exact text and its home.
- It carries the evidence I need to answer.

Settling the asks:

1. Put them to me, one at a time.
2. Settle each answer.
3. Give the steps to a fresh subagent again.

My answer to an ask is either:

- an addition to the project, the proposed one or one of mine:
  1. Write it following every file printed by `aiprinciples prose`.
  2. Commit it alone, under a short headline that fits the project's convention.
  3. Push it, never with force, so that `HEAD` is still the PR's head commit.
- the step, verified another way:
  1. Write it into the PR body as I gave it, in place of the step, changing nothing else.

When you cannot ask me, as a subagent cannot, stop and report the asks instead.
