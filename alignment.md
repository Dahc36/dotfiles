# pr-draft becomes align-pr, on top of pr-push

## Facts

- `pr-draft` is the gated one.
  - It writes the description into `PR.md`, and opens the draft PR only once I say so.
  - It stops on an open PR.
  - It trims `alignment.md` on the go-ahead.
  - It ends offering to commit the trim, then to run `/review`.
  - Only `align-build` names it.
- `pr-push` is the ungated one.
  - It pushes, then opens the draft PR or rewrites the open one.
  - It writes all a description carries, so `pr-draft` holds nothing else it needs.
  - It can be delegated to, while `pr-draft` is mine alone.
  - `align-flow` names it, runs `pr-test` after it, and trims `alignment.md` itself.

## Decisions

- `pr-draft` is renamed to `align-pr`.
  - `align-build` names it, and changes with it.
  - `make clean` unlinks the installed `pr-draft`, and `make link` links `align-pr`.
- `pr-push` stays as it is.
  - It never changes `alignment.md`.
  - It knows nothing about `align-pr`.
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
