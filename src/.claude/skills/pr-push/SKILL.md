---
name: pr-push
description: Push the current branch and open its draft PR, or rewrite the title and body of the PR it already has open, waiting for no go-ahead. Only when I invoke it, or when another skill delegates to it; never on your own initiative.
argument-hint: '[base branch, default the repository default branch]'
---

Push the current branch and open its draft PR, or rewrite the title and body of the PR it already has open.

Nothing waits for a go-ahead.

## The change

The base branch is the first of these that exists:

1. The base of the open PR.
2. `$ARGUMENTS`.
3. The default branch, the one `origin/HEAD` points at.

The change is the commits of the current branch over `origin/<base>`:

- the commits: `git log origin/<base>..HEAD`
- the diff: `git diff origin/<base>...HEAD`

Uncommitted changes are ignored.
Read every changed file in full, plus callers and callees when needed to understand the change.

## The context

Why the change exists, its decisions and its manual verification steps are the first source for the body, read before the diff.
They live in either place, or in both:

- `alignment.md` at the root of the project, which ends with the decision of how the work ships.
  - The PR in it whose work the branch's commits match carries them as a sub-list.
- The body of the open PR.

Their lines are facts for the body, not text to paste.

`alignment.md` is never changed.

## The description

The title names the change in one line, in the shortest way possible.

The body carries only:

1. Why the change exists, with the minimum context to understand the change itself.
2. The decisions the rest of the diff follows from, one line each.
   - They are a map for reading the diff, never a record of it.
     - The reviewer reads the diff anyway.
   - They come from the why, not from the diff: what had to be decided to get there.
   - A change gets a line only when no other line would lead a reviewer to expect it.
     - A file, a rename, a test, a type or a config value follows from a decision, and is never a line of its own.
   - Most of the diff shows in no line.
   - Each line carries a decision only (reasons should be explained in the "why" section)
3. How the change is verified.
   - With no steps, the section says why:
     - "Covered by CI" when tests or any automation cover everything.
     - "N/A" when the change needs no verification.
   - A manual check is numbered steps.
   - What gets a step:
     - A change to what a person sees gets one at each width the project's browser tests use.
     - A change that replaces what a person sees today gets one that opens both, so they're checked side by side.
     - A command that only produces what another step already shows gets none.
   - How a step is written:
     - It is one action the reviewer does without deciding or searching.
     - It names the place to go and the control to act on, as the repo names them.
     - When it checks something, it says the result expected.
   - Where the steps start:
     - From a state the reviewer can reach.
     - A check that needs data or setup first creates it.
       - With the exact command, seed or admin action.
       - Built from what the repo already has for that state.
   - Steps from `alignment.md` are held to all of it, and rewritten when they fall short.
   - The evidence is a separate section from the numbered steps.

The sections they go under are named by the first of these that exists:

1. The repo's PR template.
2. `CONTRIBUTING.md`, where it says how PRs are written.
3. Neither: `Context`, `Changelog` and `QA`.

No attribution line is added.

The title and the body are always in English.
Identifiers and business terms that already exist in another language stay as they are, never translated.

## Process

1. `git fetch origin`.
2. Look for the open PR of the branch with `gh pr view`.
   - NOTE: a closed or merged PR counts as none.
3. Stop and say so, touching nothing, if any of these holds:
   - the default branch is needed and `git symbolic-ref -q refs/remotes/origin/HEAD` fails
     - `git remote set-head origin -a` fixes it.
   - the base branch does not exist on origin
   - the current branch is the base branch
   - `git log origin/<base>..HEAD` prints nothing
4. Push the branch when `origin/<branch>` does not exist or is behind: `git push -u origin <branch>`.
   - Never force push; if the push is rejected, say so and stop.
5. Read the context, then the change.
6. Write the title and the body.
   - The body goes in a file outside the project.
7. Remove every decision that another one would lead a reviewer to expect.
8. Read every file printed by `aiprinciples prose` and apply them to the title and the body.
9. Post them, setting nothing else: no reviewers, labels, assignees or project.
   - With no open PR: `gh pr create --draft --base <base> --title <title> --body-file <file>`
   - With one: `gh pr edit --title <title> --body-file <file>`
10. End with the PR URL.
