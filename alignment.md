# `/align-flow` builds an `alignment.md` up to its PR

## Facts

- `/align-commit` builds the next reasonable commit of `alignment.md` and removes it from there.
  - The commit stands, with no `/refactor` and no coding principles behind it.
  - When the shipping decision is the only pending work, it reports that the build is done.
  - A decision `alignment.md` does not settle is taken from a principle of `aiprinciples implementation` that states it plainly.
    - With none, it stops as a subagent, and reports the question with a proposal: what it would implement, and the principle that would have settled it.
- `/review` finds bugs and quality problems in a PR, in separate passes, and fixes none.
  - Its bug pass never runs the project's checks.
  - Its quality pass reads `aiprinciples code`.
- `/pr-draft` writes `PR.md` and waits for my go-ahead before opening the draft PR.
  - It stops when the branch already has an open PR.
  - It drafts evidence as `TODO` placeholders and never captures it.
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
   - Each skill it calls delegates to subagents the same way:
     - a hunt:
       1. lists candidates from the diff
       2. gives each to a fresh subagent that tries to kill it, all in parallel
          - each works in a git worktree of its own, so a hunt never touches the run's working tree
       3. writes only the survivors
     - a squash gives each finding to a fresh subagent, one at a time, since fixes share one working tree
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
   1. `/bug-hunt` takes the diff and writes `bug-findings.md`, finding bugs as `/review`'s bug pass does.
      - The stated intent is `alignment.md` as git has it where the hunted range begins, or as first committed inside it.
      - Code that contradicts a decision in it is a finding, and so is work the range removed from it without building.
   2. `/bug-squash` fixes every proven finding and settles every unsettled one.
      - A fix stays fixed: a check the repo already runs by itself would fail if the bug came back.
        - The new case goes where that code's checks live, fails before the fix and passes after.
        - The case and the fix are one commit.
      - When no such check can reach the bug, it fixes nothing and asks me, proposing the smallest addition to the repo's testing or local setup that would.
      - When the repo lacks the means to settle a finding, it asks me the same way.
5. A quality pass:
   1. `/quality-hunt` takes the diff and writes `quality-findings.md`, finding what `/review`'s quality pass finds, in code and in documentation.
      - It looks for what is hard to maintain or read, what could be simpler, and what invites a mistake.
      - It reads no principles.
   2. `/quality-squash` settles each finding's fix on a practice of the repo or a principle from `aiprinciples code prose`.
      - Only one that states the fix plainly counts: it never bends a practice or a principle to fit.
      - A practice is what the repo states in its docs or enforces with its tooling.
        - A convention the code only follows is evidence for a proposal, never grounds for a fix.
      - With none, or when one should be added, it asks me, with a proposal.
      - A proposal is the exact text and its home, which I confirm, adjust or move:
        - a principle in `aiprinciples --dir`, when the idea holds in any repo
        - a practice in the repo, where it already documents its conventions, when it is that repo's own
      - An accepted practice goes in the fix's commit.
      - An accepted principle is committed alone in dotfiles, under a short headline, and never pushed.
6. A squash runs as a subagent, so its asks reach me through `/align-flow`:
   1. The squash fixes every finding it can, removing each from the findings file.
   2. A finding that needs me stays in the file, with the ask, the proposal and the evidence I need to answer.
   3. `/align-flow` puts those to me one at a time and writes each answer next to its finding.
   4. A fresh squash takes the answered findings.
   5. The next hunt starts once the file is empty.
   - NOTE: the file holds only what is left, so a session can stop anywhere and resume.
7. A pass repeats its hunt and squash until a round changes nothing in the repo.
   - Before fixing, a squash reads the fix commits of the range it was given.
   - A fix that would undo one of them is not made: the finding becomes an ask, with the commit and the reason of each side.
8. A finding closed with no fix still leaves something in the repo:
   - a refuted bug suspicion leaves a test showing the behavior is right
   - a quality finding I say to leave leaves a practice or a principle saying so
   - A later hunt may raise it again: the squash finds what was left, and drops it.
9. The PR loop:
   1. `/pr-push`, a new skill, pushes the branch and opens the draft PR, or rewrites the title and body of the open one.
      - It waits for no go-ahead.
      - `/pr-draft` is untouched.
      - It defines a description shorter than `/pr-draft`'s: why the change exists, the decisions the diff does not explain, and how it is verified.
      - Manual verification is numbered steps, each with its evidence right under it, in whatever form `/pr-test` produced.
      - The repo's PR template, then its `CONTRIBUTING.md`, name the sections.
      - With neither, the sections are `Context`, `Changelog` and `QA`.
   2. `/pr-test`, a new skill, runs the manual steps the PR describes and puts their evidence in the PR body.
      - When the repo lacks the instructions or the tools to do so, it asks me.
      - A step whose result is not the expected one becomes a proven finding in `bug-findings.md`, for the bug pass that follows.
   3. The bug, quality and bug passes run again, on the whole PR.
   4. Any fix sends it back to the first step of this loop; a round with no fix ends it.
10. Work that ships with no PR gets no PR loop:
    1. The bug, quality and bug passes run over everything the run committed.
    2. I am pinged that the work is built.
11. `alignment.md` lives through the run's commits, and the run's last commit removes it:
    1. A run starts from a working tree that is clean, or whose only change is `alignment.md`.
    2. An uncommitted `alignment.md` becomes the first commit on the approved branch.
    3. When the last loop ends, what was kept only for the PR is dropped, and the removal of `alignment.md` is committed and pushed.
    4. What other PRs still need is written back as `alignment.md`, uncommitted, for the next run.
    - NOTE: an `alignment.md` committed on the base shows in the PR as a deletion.
12. `/review` is untouched: each hunt states its own pass, in a few lines.
13. Every skill is as small as it can be.
14. Only the PR description gets a defined shape.
    - Every other output is read by agents: what it explains matters, its format does not.
15. My prose principles, the files printed by `aiprinciples prose`, are followed by:
    - the PR title and body
    - an accepted practice or principle
    - every edit to `alignment.md`
16. The findings files sit at the root of the repo and are never committed, as `review.md` and `PR.md` are.
17. Only I invoke `/align-flow`; every other new skill can also be invoked by an agent, as `/align-build` can.
18. The skills improve the repo and my principles over time, through what they ask me.
    - No skill says so, so that none holds back a question.
19. It ships with no PR, as commits on `main`: one per skill, `/align-flow` last.
