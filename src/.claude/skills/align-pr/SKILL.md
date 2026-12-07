---
name: align-pr
description: Open the draft PR of the work agreed in alignment.md, or rewrite the one already open, then clear the PR out of alignment.md.
argument-hint: '[base branch, default the repository default branch]'
disable-model-invocation: true
---

Open the draft PR of the current branch, or rewrite the one it already has open, then clear the PR out of `alignment.md`.

Nothing waits for a go-ahead: typing it is the go-ahead.

`alignment.md` is the output of `/align`: a short list of facts and agreed decisions, at the root of the project.
Its last decision is how the work ships.
The PR in it whose work the branch's commits match carries a sub-list of what the PR body needs.

## The PR

Refuse to start, touching nothing, when anything but `alignment.md` and the findings files is uncommitted.

The findings files are `bug-findings.md` and `quality-findings.md`, at the root of the project.

1. Run `/pr-push $ARGUMENTS` in a subagent, which invokes it through the Skill tool.
   - It pushes the branch and opens the draft PR, or rewrites the title and body of the open one.
2. When it stops with no PR open, say why and stop too, touching nothing.
3. Tell me the PR URL.

## The cleanup

With the PR open, its body is the only home of what the sub-list held.
With no `alignment.md`, there is no cleanup.

1. Read `alignment.md` as it is on disk, uncommitted edits included.
2. Take the work left from it: the file without the PR.
   - The PR's sub-list is gone.
   - The PR is gone from the shipping decision.
3. Remove the whole file from the PR's branch, without offering.
   - Tracked: commit the removal alone, and push it, never with force.
   - Untracked: delete it, with no commit.
4. When work is left:
   1. Write it as `alignment.md` at the root, uncommitted, so I can review it.
      - It follows every file printed by `aiprinciples prose`.
   2. Say so, and offer to commit it in a new branch.
      - The offer names the branch, its base and the reason, in one line.
      - The base is the PR's branch when the work left builds on the PR, the default branch otherwise.
      - The name comes from the headline of the next PR in the shipping decision.
        - When it lists none, from the headline of the work left.
   3. When I accept:
      1. Switch to the new branch.
      2. Commit the file alone, as `align: <headline>`.
         - My edits to it are part of what is committed.
      3. Come back to the PR's branch.
      - NOTE: the new branch is not pushed.
   4. When I decline, remove the file, and the work left with it.

Either way, it ends on the PR's branch, with no `alignment.md` at the root.

## The offers

1. When the PR body has manual steps, offer to run `/pr-test`.
2. Offer to run `/review` on the open PR.
