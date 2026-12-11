---
name: align-flow
description: Build what alignment.md asks for, up to an open draft PR, one commit at a time, the whole change hunted for bugs and quality problems.
disable-model-invocation: true
---

Build what `alignment.md` asks for, up to an open draft PR, stopping only for what needs me.

`alignment.md` is the output of `/align`: a short list of facts and agreed decisions, at the root of the project.
Its last decision is how the work ships.
Every edit to it follows every file printed by `aiprinciples prose`.

## The run

A run covers one PR: with several in the shipping decision, the next one not open yet.
I run it again for the next PR.

Work that ships with no PR is one run.

Refuse to start, touching nothing, when either holds:

- there is no `alignment.md`
- anything but `alignment.md` and the findings files is uncommitted

The findings files are `bug-findings.md` and `quality-findings.md`, at the root of the project.
They are never committed.

## Delegating

Hold as little context as you can: every step a separate agent can do goes to a fresh subagent.

- Each skill named here runs in a subagent of its own, which invokes it through the Skill tool.
- Choosing the next step is yours.
- Asking me is yours, since a subagent cannot.
  - It stops and reports what needs me, or leaves it in a findings file.
  - Put each ask to me, one at a time, with its proposal and the evidence I need to answer.

A commit of yours holds one change alone, under a short headline that fits the repo's convention.

## The branch

Start by proposing the run's branch and its base, with the reason, and wait until I approve or correct it:

- a new branch from the default branch
- a new branch on top of an existing one
- the current branch

The whole change is the range from the base up to `HEAD`.
The base is:

- with a PR, the branch the PR goes to
  - The hunts and the squashes take it as origin has it: `origin/<branch>`.
  - NOTE: the range is then what the PR shows.
- with no PR, the commit the run starts from

Once approved:

1. Switch to the branch.
2. Write the base into the shipping decision, under its PR when it has one.
3. Commit `alignment.md`.

## The build

`/align-commit`, told the PR the run covers, builds the next commit.
Repeat it until it finds nothing left to build for the run.

When `/align-commit` stops on a question:

1. Put it to me.
2. Settle my answer:
   - A principle I accept:
     1. Write it following every file printed by `aiprinciples prose`.
     2. Commit it, in the repo that holds it.
        - Never push it.
   - An answer that leaves no principle:
     1. Record it in `alignment.md`, as a decision.
     2. Commit it.
3. Run `/align-commit` again.

## The passes

Once the build is done, the passes over the whole change:

1. A bug pass.
2. A quality pass.
3. When the quality pass added a commit, a bug pass again, since quality fixes can add bugs or uncover them.

A pass repeats its round until one adds no commit.

The round of a bug pass:

1. `/bug-hunt <base>` hunts the whole change into `bug-findings.md`.
   - Every finding I ignored is then removed from it.
2. With a `bug-findings.md`, `/bug-squash <base>` closes its findings.
3. While the file is still there, every finding left in it waits on me:
   1. Put each to me.
   2. Write each answer next to its finding.
      - A finding I ignore gets no answer: it is removed.
   3. A fresh `/bug-squash <base>` takes the answered findings.

The round of a quality pass is the same, with `/quality-hunt`, `/quality-squash` and `quality-findings.md`.

## Ignored findings

I can answer any finding by ignoring it: it stays as it is, and the run goes on.
Never propose it: it is mine to bring up.

When I ignore a finding:

1. Remove it from its findings file.
   - When no finding is left, the file is removed.
2. Record it in the shipping decision, next to the base: where it sits and its harm, in one line.
3. Commit `alignment.md`.

A finding is one I ignored when it shows the same harm at the same place.

- Another harm at that place is a finding like any other.

## The PR loop

Work that ships with no PR skips this loop.

1. `/pr-push <base>` pushes the branch and opens the draft PR, or rewrites the title and body of the open one.
2. Leave the PR body as the only home of why the change exists, its decisions and its manual steps:
   1. Remove them from `alignment.md`, keeping the base and the ignored findings under the PR.
   2. Commit it, and push it.
   - NOTE: a later round finds them gone already.
3. `/pr-test` runs the manual steps of the PR and puts their evidence in its body.
   - Its findings wait in `bug-findings.md` for the bug pass that follows.
   - NOTE: when the PR body has no manual steps, it runs nothing, and the loop goes on.
4. With a `bug-findings.md`, a bug pass.
5. When the pass added a commit, go back to the first step.

When `/pr-test` stops on asks:

1. Put each to me.
2. Settle my answer:
   - An addition to the project, the proposed one or one of mine:
     1. Write it following every file printed by `aiprinciples prose`.
     2. Commit it, and push it.
   - The step, verified another way:
     1. Write it into the PR body as I gave it, in place of the step.
3. Run `/pr-test` again.

## The end

1. Remove `alignment.md` and commit the removal.
   - With a PR, push it.
   - NOTE: `alignment.md` is temporary: the history of the work is the only trace it leaves.
2. When the shipping decision lists other PRs, put `alignment.md` back, uncommitted, for the next run.
   - The run's PR is left out of it.
3. End by telling me that the PR is up, with its URL, or that the work is built.

## Resuming

A run that stopped is resumed by running it again, since the repo holds where it was:

- A base in the shipping decision marks the run to resume.
  - Its branch is not proposed again.
- A findings file is a pass to finish first, over the whole change.
- An open PR of the branch is the PR loop, from its first step.
- Otherwise, the run goes on from the build.
