# `/align-flow` builds an `alignment.md` up to its PR

## Facts

- `/align-commit` builds the next reasonable commit of `alignment.md` and removes it from there.
  - The commit stands, with no `/refactor` and no coding principles behind it.
  - When the shipping decision is the only pending work, it reports that the build is done.
  - A decision `alignment.md` does not settle is taken from a principle of `aiprinciples implementation` that states it plainly.
    - With none, it stops as a subagent, and reports the question with a proposal: what it would implement, and the principle that would have settled it.
- `/bug-hunt <commit>` hunts the bugs of the range from that commit up to `HEAD`, and adds the survivors to `bug-findings.md`.
  - Each finding is proven or unsettled.
  - The findings already in the file stay.
  - Its stated intent is `alignment.md` as git has it where the range begins, or as first committed inside it.
- `/bug-squash <commit>` closes the findings of `bug-findings.md`, each in a commit of its own.
  - A bug is fixed along with a case that fails if it comes back.
  - A refuted suspicion leaves a case showing the behavior is right.
  - A finding that needs me stays in the file as an ask, with a proposal and the evidence.
  - A finding I answered is closed as the answer says.
- `/quality-hunt <commit>` hunts the quality problems of the range from that commit up to `HEAD`, and adds the survivors to `quality-findings.md`.
  - Each finding carries the harm, as work someone will have to do, and proposes no fix.
  - The findings already in the file stay.
  - It reads no principles.
- `/quality-squash <commit>` closes the findings of `quality-findings.md`, each in a commit of its own.
  - A fix stands on a practice of the repo or a principle that states it plainly.
  - A finding that needs me stays in the file as an ask, with a proposal and the evidence.
  - A finding I answered is closed as the answer says.
- `/pr-push <base branch>` pushes the branch and opens the draft PR, or rewrites the title and body of the open one.
  - With no argument, the base is the default branch.
  - An open PR keeps its base.
  - It reads why the change exists, its decisions and its manual steps from `alignment.md`, from the body of the open PR, or from both.
  - Manual verification is numbered steps, each with its evidence right under it.
  - Evidence already in the body of the open PR stays under its step, in whatever form it has.
  - A step with no evidence yet gets no placeholder.
- `/pr-draft` drafts evidence as `TODO` placeholders and never captures it.
- A subagent can spawn subagents and invoke skills.
  - It sees only the skills without `disable-model-invocation: true`.
  - It cannot ask me anything: its final report to its caller is its only way out.
- `gh pr create` and `gh pr edit` upload an image or a video with `--attach`.
  - A reference to the local file in the body is rewritten to point at the uploaded one.
- A ping fires when the main session waits for me: `ping.sh` hooks the permission, idle and question prompts.

## Decisions

1. `/align-flow` builds what `alignment.md` asks for, up to an open draft PR, then pings me that the PR is up.
   - A run covers one PR: with several in the shipping decision, the next one not open yet.
   - I run it again for the next PR.
   - It starts by proposing the run's branch, with its reason, and I approve or correct it:
     - a new branch from the default branch
     - a new branch on top of an existing one
     - the current branch
   - It writes the approved base into the shipping decision, under the PR it belongs to.
     - The whole-change rounds hunt from that base up to `HEAD`.
     - A resumed session reads it there.
2. It is an orchestrator that holds little context: every step a separate agent can do goes to one.
   - Each skill it calls delegates to subagents the same way.
3. The commit loop, repeated until the branch is ready for a PR:
   1. `/align-commit` builds the next commit.
      - When it stops on a question, I am asked as for a squash's ask.
      - A principle I accept is committed alone in dotfiles, under a short headline, and never pushed.
      - An answer that leaves no principle is recorded in `alignment.md` as a decision.
      - Then it runs again.
   2. A bug pass.
   3. A quality pass.
   4. A bug pass again, since quality fixes can add bugs or uncover them.
   - The build is one commit, and each fix from a pass is a commit of its own on top.
   - Every commit stands.
   - The hunts read the step so far: from the commit before the build up to `HEAD`.
4. A bug pass:
   1. `/bug-hunt` hunts the range.
   2. `/bug-squash` closes the findings.
5. A quality pass:
   1. `/quality-hunt` hunts the range.
   2. `/quality-squash` closes the findings.
6. A squash runs as a subagent, so its asks reach me through `/align-flow`:
   1. The squash fixes every finding it can, removing each from the findings file.
   2. A finding that needs me stays in the file, with the ask, the proposal and the evidence I need to answer.
   3. `/align-flow` puts those to me one at a time and writes each answer next to its finding.
   4. A fresh squash takes the answered findings.
   5. The next hunt starts once the file is empty.
   - NOTE: the file holds only what is left, so a session can stop anywhere and resume.
7. A pass repeats its hunt and squash until a round changes nothing in the repo.
8. The PR loop:
   1. `/pr-push` pushes the branch and opens the draft PR, or rewrites the title and body of the open one.
   2. `/pr-test`, a new skill, runs the manual steps the PR describes and puts their evidence in the PR body.
      - The evidence of a step goes right under it, in whatever form shows its result.
      - When the repo lacks the instructions or the tools to do so, it asks me.
      - A step whose result is not the expected one becomes a proven finding in `bug-findings.md`, for the bug pass that follows.
   3. The bug, quality and bug passes run again, on the whole PR.
   4. Any fix sends it back to the first step of this loop; a round with no fix ends it.
9. Work that ships with no PR gets no PR loop:
   1. The bug, quality and bug passes run over everything the run committed.
   2. I am pinged that the work is built.
10. `alignment.md` lives through the run's commits, and the run's last commit removes it:
    1. A run starts from a working tree that is clean, or whose only change is `alignment.md`.
    2. An uncommitted `alignment.md` becomes the first commit on the approved branch.
    3. When the last loop ends, what was kept only for the PR is dropped, and the removal of `alignment.md` is committed and pushed.
    4. What other PRs still need is written back as `alignment.md`, uncommitted, for the next run.
    - NOTE: an `alignment.md` committed on the base shows in the PR as a deletion.
11. Every skill is as small as it can be.
12. Only the PR description gets a defined shape.
    - Every other output is read by agents: what it explains matters, its format does not.
13. My prose principles, the files printed by `aiprinciples prose`, are followed by:
    - the PR title and body
    - an accepted principle
    - every edit to `alignment.md`
14. The findings files sit at the root of the repo and are never committed, as `review.md` and `PR.md` are.
15. Only I invoke `/align-flow`; every other new skill can also be invoked by an agent, as `/align-build` can.
16. The skills improve the repo and my principles over time, through what they ask me.
    - No skill says so, so that none holds back a question.
17. It ships with no PR, as commits on `main`: one per skill, `/align-flow` last.
