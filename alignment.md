# pr-draft becomes align-pr, on top of pr-push

## Facts

- `pr-draft` is the gated one.
  - It writes the description into `PR.md`, and opens the draft PR only once I say so.
  - Only `align-build` names it.
- `pr-push` is the ungated one.
  - It pushes, then opens the draft PR or rewrites the open one.
  - `align-flow` names it, and runs `pr-test` after it.
- Both state on their own, in near the same words:
  - the change: the base, the commits and the diff
  - the context read from `alignment.md`
  - what the description carries: the why, the decisions, the verification
  - where the section names come from
  - the English rule
  - the conditions to stop on
  - the push, never forced
  - `gh pr create --draft`
- Where they differ:
  - An open PR: `pr-draft` stops, `pr-push` rewrites it.
  - The base: `pr-push` takes the open PR's base first.
  - `alignment.md`: `pr-draft` trims it on the go-ahead, `pr-push` never changes it.
    - `align-flow` trims it after `pr-push`.
  - The sections with no template and no `CONTRIBUTING.md`:
    - `pr-draft`: the shape that best explains the change
    - `pr-push`: `Context`, `Changelog` and `QA`
  - The evidence:
    - `pr-draft` drafts `TODO` embeds inside the verification section.
    - `pr-push` asks for a separate section, which `pr-test` fills.
  - Rules only `pr-push` has:
    - the decisions are a map for reading the diff
    - a visual change is checked at each width the browser tests use
    - a replaced look is checked side by side
  - Rules only `pr-draft` has:
    - a step is one action, starts from a reachable state and says the result expected
    - `N/A` when no testing is needed
    - `(INFERRED)` on a why that had to be guessed
  - The body file: `PR.md` at the root for `pr-draft`, a file outside the project for `pr-push`.
  - The ending: `pr-draft` offers to commit the trim, then to run `/review`.
  - Invocation: `pr-draft` is mine alone, `pr-push` can be delegated to.

## Decisions

- `pr-draft` is renamed to `align-pr`.
  - `align-build` names it, and changes with it.
  - `make clean` unlinks the installed `pr-draft`, and `make link` links `align-pr`.
- `pr-push` stays as it is, but for what it absorbs from `pr-draft`.
  - It never changes `alignment.md`.
  - It knows nothing about `align-pr`.
- `pr-push` absorbs the step rules only `pr-draft` has:
  - a step is one action the reviewer does without deciding or searching
  - the steps start from a state the reviewer can reach
    - a check that needs data or setup first creates it, with the exact command, seed or admin action
    - built from what the repo already has for that state
  - a step that checks something says the result expected
  - steps from `alignment.md` are held to this too, and rewritten when they fall short
- The `(INFERRED)` mark is dropped, and moves nowhere.
- The evidence placeholders are dropped, and move nowhere: `pr-test` captures the evidence.
- The open shape of `pr-draft` is dropped: `Context`, `Changelog` and `QA` stay the last fallback of `pr-push`.
- The verification rules of `pr-push` are grouped by what they cover, each group read on its own:
  1. When there are no steps: what the section says instead.
     - "Covered by CI" when automation covers everything.
     - `N/A` when the change needs no verification, absorbed from `pr-draft`.
  2. What gets a step: the widths, the side by side, the command another step already shows.
  3. How a step is written: one action, the place and the control, the result expected.
  4. Where the steps start: the reachable state and its setup.
  - Outside the groups, as lines of their own:
    - steps from `alignment.md` are held to all of it
    - the evidence is a separate section
- `align-flow` keeps its own cleanup of `alignment.md`, as today.
- `align-pr` writes no `PR.md`.
- `align-pr` waits for no go-ahead: typing it is the go-ahead.
  - It stays mine alone to invoke.
  - It no longer stops on an open PR: `pr-push` rewrites it.
- `align-pr` refuses to start, touching nothing, when anything but `alignment.md` and the findings files is uncommitted.
  - It is the condition `align-flow` refuses on.
  - `pr-push` keeps ignoring uncommitted changes.
- `align-pr` runs `pr-push` in a subagent, which invokes it through the Skill tool.
  - It passes its argument on, as the base branch.
  - When `pr-push` stops with no PR open, `align-pr` says why and stops too, touching nothing.
- `align-pr` owns the cleanup of `alignment.md`, once the PR is open:
  1. It removes the whole file from the PR's branch, commits and pushes, without offering.
  2. The work left is the file without the PR: its sub-list gone, and the PR gone from the shipping decision.
  3. When work is left, it says so, and offers to commit it in a new branch.
     - Before offering, it writes the work left as `alignment.md` at the root, uncommitted, so I can review it.
     - My edits to it are part of what is committed.
     - The offer names the branch, its base and the reason, in one line.
     - The base is the PR's branch when the work left builds on the PR, the default branch otherwise.
     - The name comes from the headline of the next PR in the shipping decision, or from the headline of the work left when it lists none.
  4. Accepting commits the work left on the new branch, alone, as `align: <headline>`.
     - It switches to the new branch to commit, then comes back to the PR's branch.
     - The new branch is not pushed.
  5. Declining removes the copy at the root, and the work left with it.
  - Either way, it ends on the PR's branch, with no `alignment.md` at the root.
- The cleanup reads `alignment.md` as it is on disk before removing it:
  - untracked: the file is deleted, with no commit
  - tracked, with uncommitted edits: the edits count in the work left
  - no file: no cleanup, and `align-pr` goes on to its offers
- After the cleanup, `align-pr` offers to run `/pr-test`, only when the PR body has manual steps.
- Its last step is the offer to run `/review` on the open PR, as today.
- The work ships with no PR, as commits on `main`.
