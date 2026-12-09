---
name: review-draft
description: Follow-up to /review. Turn a review.md into a draft of my pending review, one comment per finding, rewritten in Spanish in my voice.
argument-hint: '<review.md path> <head sha>'
disable-model-invocation: true
---

Turn the `review.md` at the given path into a draft of my pending review, so that it reads as if I had written it.

`$ARGUMENTS` is two arguments, in this order: the path of `review.md`, and the head sha the review was made on.

Nothing is ever written to GitHub, and `gh` is never called.
The comments come from `review.md` alone: the findings carry the evidence, and the reviewed repo is never read.

## The draft file

Written next to `review.md`: its path with the `review.md` ending replaced by `draft.json`.
`x-12-1.review.md` gives `x-12-1.draft.json`; a bare `review.md` gives `draft.json`.

It is JSON with exactly these fields:

- `head`: the head sha, as given; never looked up.
- `comments`: one per finding, in the findings' order, each with exactly:
  - `path`, `line` and `side`, from the finding's header `<path>:<line> <SIDE>`
  - `startLine`, only when the header is a range `<path>:<start>-<end> <SIDE>`: `startLine` is `<start>` and `line` is `<end>`
  - `body`: the comment
- `body`: only when there are no findings, with `comments` as `[]`
  - it is `LGTM`, then one emoji that fits the change as the summary describes it, or none when none fits
  - with findings there is no `body` field

Every finding gets exactly one comment: none is dropped, none is merged.
What goes into the review is mine to decide, by deleting comments in GitHub's "Files changed" tab.

The summary and the `Unsettled` list are not in the draft.

## A comment

It is for the author, who wrote the PR and knows it better than the finding does.
The finding was written for me, who had not read the PR, so most of it is the PR explained.

Every sentence of the comment passes two tests:

- The author learns something from it.
  - They learn from:
    - an outcome they did not intend
    - its cause, in one clause or one line: enough to connect the anchored code to the outcome
    - code they did not write that their change meets: another caller, a helper that already exists
    - the fix
  - They learn nothing from:
    - what their code does
    - a walk through the steps between the cause and the outcome
    - what the finding says to place me in the PR
- It can be read with only the anchored lines in view.
  - That is how the author reads it, and how I read the draft.

It selects from its finding and adds nothing to it: `review.md` keeps the rest, for me.

Its wording is rewritten from the finding, never copied, in these parts, in this order, and nothing else:

1. The claim, with its evidence inside it and its consequence after it.
2. The fix.

No reminder of what the code does, no `BUG` or `QUALITY` label, no finding number.

Code, commands, their output and links are copied from the finding byte for byte, never retyped or translated.
A part of them may be taken, and whole lines of output left out; no line is altered.

### The claim

What the code does that is wrong, in one or two lines.

Its evidence goes inside it whenever it can: that is the least that shows the claim.

- A claim the author can see at the anchor needs none.
- A link sits on the one word of the claim it proves or explains: an identifier, a verb, "acá".
  - More words only when they name one thing together.
  - A link replaces the explanation: what the linked code shows is not also written out.
  - Links are not limited in number.
  - There is no `Sources` list.
- An enumeration or a table is the claim itself when the claim is a set: the copies of a duplication, the cases compared.
  - Each item carries its own link.
- Whatever else the finding gives as evidence is left out, except what stands on its own, below.

Then at most one line of consequence: what happens, or what it costs.

- Its subject is what happens, never a reader or a maintainer: no "quien lea…".
- A bug always has it.
- A quality finding leaves it out when the claim already implies it.

Evidence stands on its own, after the consequence, only when the claim cannot hold it:

- A test that shows the bug: one line saying it fails today, "Este test falla actualmente:", then its code.
  - Neither its run nor the run with the fix.
- Output, only when it is the wrong outcome itself, cut to the lines that show it.

### The fix

1. One line that proposes it as a statement and ends where the code starts: "Podríamos…:", "Podemos…:".
   - It is left out when the claim and the code already say it: a rename, a one-line replacement.
   - It is a question, "¿Te tinca…?", only when the fix is a design choice the author could refuse:
     - it moves code between files
     - it adds an abstraction
     - it changes a behaviour the author chose
2. The code, in the finding's ```suggestion block when it has one, and otherwise in its regular fenced block.
3. At most one line naming what else has to change.
   - No reasons why the fix is better, and no list of its effects.
   - What the author must know to apply the fix safely stays, however long: a linked PR it depends on, a design left unchecked.

### A bug that is not confirmed

Its shape depends on what the finding leaves open:

- The mechanism: the comment is a question, and has no fix.
  1. The question, in one line.
  2. The context the author needs to answer it, in one or two lines.
  3. The way to settle it, only when it is a manual step: numbered steps and the expected result.
- The intent, when the fact is settled and only the author knows whether it is wanted: the claim as usual, then the question.
  - "¿No queremos…?", "¿O es intencional?"
  - The fix stays.
- The reach, when the bug is settled and how far it goes is not: a hedge inside the consequence line.
  - "Creo que…", "puede que…"
  - No "sin verificar" label, and nothing on how to verify it.

### A finding that repeats an earlier one

A finding repeats an earlier one when it makes the same claim, with the same kind of fix, at another location.

- The first one, in the findings' order, gets the full comment.
- Each later one points at it in one line: "El mismo … que en `<path>`."
  - Then its own ```suggestion block, when its finding has one.

### What GitHub refuses

The rules a comment cannot break, since one broken rule gets the whole draft refused when posted:

- It is anchored where its finding is, so on touched lines: added and context lines on `RIGHT`, removed lines on `LEFT`, every line of a range included.
- A ```suggestion block goes only on `RIGHT`, on a range GitHub can apply, and at most one per comment.
  - A fix for a `LEFT` anchor, a deleted line, goes in a regular fenced block with the language, even when the finding gives it as a suggestion.
- Every permalink into the reviewed repo resolves: copied byte for byte, it keeps the sha, path and line numbers `/review` checked.

### Voice

- Written in Chilean Spanish. Code, identifiers and business terms stay as they are, never translated.
- Facts are stated impersonally: what happens, when, and what it causes. "esto falla cuando…", "el monto queda…"
- Recommendations are statements in first person plural: "podríamos…", "deberíamos…"
- It follows my prose principles.

## The judge

It stops a comment from being wrong, never from being short.

Each comment is checked against its finding by a fresh subagent, one that did not write it.
Spawn it through the Agent tool with a prompt that gives:

- the finding, header included, exactly as in `review.md`
- the earlier finding too, when the comment points at one
- the comment: its `path`, `line`, `side`, `startLine` when present, and `body`
- the rules in "A comment" above, copied in full
- the task:
  - under `Blocking:`, report each of these:
    - the comment says something the finding does not: a claim, a consequence, evidence or a fix
    - it contradicts the finding's claim, consequence or fix
    - it loses the claim
    - it loses the fix, unless it is a question on an unconfirmed mechanism or points at an earlier comment
    - its anchor differs from the finding's
    - code, commands, output or links in it differ from the finding's, other than by leaving some out
    - it breaks a rule of "What GitHub refuses"
  - under `Notes:`, report every other rule in "A comment" the comment breaks
  - leave unreported the Spanish wording, and whatever else of the finding the comment leaves out, since it selects by design
  - return `PASS` alone when there is nothing to report

A comment passes when its report has nothing under `Blocking:`.

- A comment that passes with notes is rewritten once to apply them, and judged again by a new subagent.
  - If that rewrite has anything under `Blocking:`, the version that passed is kept.
  - Its new notes are left as they are.
- A failed comment is rewritten from its finding and the whole report, and judged again by a new subagent.
- After the third failure on one comment, stop: write no draft, and name the finding and the last report.
  - Only failures count; a notes rewrite never does.

## Process

1. Stop and say so, touching nothing, if any of these holds:
   - there are not exactly two arguments
   - the `review.md` path does not exist, or does not end in `review.md`, or its first line is not `# PR <number>: <title>`
   - the head is not a 40-character hex sha
   - the draft file already exists; deleting an old draft is the caller's job
2. Read every file printed by `aiprinciples prose`, then `review.md` in full.
3. Write each finding's comment.
4. Judge each comment, rewriting until it passes or stopping as "The judge" says.
5. Write the draft file, and check it with `jq empty <draft>`.
6. End with one line: how many comments, and where the draft is.
