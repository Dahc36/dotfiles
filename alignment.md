# Alignment: review skills from the gap between drafts and posted reviews

## Facts

Measured on 2026-12-09, over every draft in `~/code/loop-review/reviews/` against my submitted reviews on GitHub.

- The three skills have not changed since 2026-11-05, so every draft compared comes from their current wording.
- `/review-bulk` only orchestrates.
  - What a finding is, and how it is argued, comes from `/review`.
  - What a comment says comes from `/review-draft`, and its judge.
- On the PRs I submitted a review for, about a quarter of the draft comments were posted.
  - Bugs survive less than quality findings: about 1 in 6 against 1 in 3.
  - Many PRs were approved with every draft comment deleted.
  - The findings on documentation pages were almost all deleted.
- Of the comments I posted, nearly all were rewritten.
  - Only two were posted as drafted.
  - The median comment lost half its length; none grew.
- What I cut:
  - the consequence told through a reader, "Quien lea…": in a third of the drafts, in none of the posted
  - the output of commands: most of it
    - the failing test's code stays, its run and the run with the fix go
  - the `Sources` list: most of it
    - one or two links stay, moved inline into the sentence they prove
  - the follow-on instructions after the fix: other call sites, the other country, the docs
- What I keep:
  - the fix's code, mostly byte for byte
  - the opening claim, often shortened to one line
- What I change:
  - "¿Te parece…?" and "¿Te tinca…?" become "Podríamos…": the question opens most drafts and few posted comments
  - a finding that repeats another becomes one line pointing at the first, "Lo mismo acá"
  - an unverified bug becomes a short question to the author
  - a finding outside what I can check is posted with "la IA dice…"
  - sometimes the fix itself, for a simpler one or one the repo already has a tool for
- Some comments I wrote by hand merge several draft findings into one, at their shared cause.
- I write a one-line review body, "Un nit", "Una sugerencia de implementación"; the draft has none when there are findings.
- The judge of `/review-draft` blocks a comment that drops anything of its finding, evidence and consequence included.
  - A shorter comment needs a different judge, not only different comment rules.
- `Dahc36/dotfiles` is public, and the reviewed repos are private.
  - Nothing lifted from a real review can go into a `SKILL.md` or this file.

## Decisions

1. The work is the comment's shape: a draft comment should need no editing before I post it.
   - Deleting a comment is cheap; editing one is the cost to cut.
   - The bar for a finding stays as it is.
     - My suspicion: comments in my style get deleted less. The next drafts will tell.
2. Only `/review-draft` and its judge change; `/review` stays as it is.
   - `review.md` is for me, and keeps the full evidence.
   - The comment is for the author, and selects from the finding.
   - In `/review-draft`, what the decisions below do not name stays: the draft file, the anchors, the language, the order of a comment's parts, the process.
3. A comment opens with the claim, then at most one line of consequence.
   - The claim: what the code does that is wrong, in one or two lines.
   - The consequence: what happens or what it costs, with no reader as its subject.
     - A quality finding leaves it out when the claim already implies it.
     - A bug always has it.
4. The evidence is the least that shows the claim, and only what the author cannot see at the anchor.
   - A claim visible at the anchor gets none.
   - A link sits on the words it proves: inline in the sentence, or on the item of an enumeration.
     - No `Sources` list.
     - Links are still copied byte for byte.
   - A test that shows the bug: its code, and one line saying it fails today.
     - Neither its run nor the run with the fix.
   - Other output stays only when it is the wrong outcome itself, cut to the lines that show it.
   - An enumeration or a table stays only when it is the claim: the copies of a duplication, the cases compared.
5. The fix is proposed as a statement, in one line ending where the code starts: "Podríamos…:", "Podemos…:".
   - The line is left out when the claim and the suggestion already say it: a rename, a one-line replacement.
   - A question, "¿Te tinca…?", only when the fix is a design choice the author could refuse.
     - It moves code between files, adds an abstraction, or changes a behaviour the author chose.
   - The code is copied byte for byte, in a ```suggestion block when it applies at the anchor.
   - After the code, at most one line naming what else has to change.
     - No reasons why the fix is better, no list of its effects.
     - Exception: what the author must know to apply the fix safely stays.
6. A bug that is not confirmed takes one of three shapes:
   - The mechanism is not confirmed: the comment is a question.
     1. The question, in one line.
     2. The context the author needs to answer it, in one or two lines.
     3. The way to settle it, only when it is a manual step: numbered steps and the expected result.
     - No fix; it stays in `review.md`.
   - The fact is settled and the intent is the author's: the claim as usual, then the question, "¿No queremos…?", "¿O es intencional?".
     - The fix stays.
   - The bug is settled and its reach is not: a hedge inside the consequence line, "Creo que…", "puede que…".
     - No "sin verificar" label, and nothing on how to verify it.
7. A finding that repeats an earlier one gets one line pointing at it.
   - It repeats when it makes the same claim, with the same kind of fix, at another location.
   - The first in "Files changed" order gets the full comment.
   - Each later one: "El mismo … que en `<path>`.", then its own ```suggestion block when it has one.
   - Every finding still gets exactly one comment: none dropped, none merged.
     - Merging findings that share a cause stays mine.
8. The judge stops a comment from being wrong, and no longer from being short.
   - Blocking:
     - it says something the finding does not: a claim, a consequence, evidence or a fix
     - it contradicts the finding's claim, consequence or fix
     - it loses the claim
     - it loses the fix where its shape calls for one
       - every shape but the question on an unconfirmed mechanism and the pointer to an earlier comment
     - its anchor differs from the finding's
     - code, commands, output or links in it differ from the finding's
       - a subset is fine, and whole lines of output may be left out; no line is altered
     - it breaks a rule GitHub refuses the draft for
   - Notes: every rule of decisions 3 to 7 it breaks.
   - The rewrites and the stop after the third failure stay as they are.
9. The skill shows the voice through phrases next to each rule, and carries no full example comment.
   - "Podríamos…:", "Este test falla actualmente:", "El mismo … que en `<path>`.", "¿O es intencional?"
   - Invented full examples are the first thing to add if the drafts still miss my style.
10. Three of my edits stay mine, outside the skill:
    - saying a finding came from the AI
    - the review body
    - replacing the fix with a simpler one
11. The change is tested by drafting past findings again and comparing with what I posted.
    1. Take about six past rounds whose comments I posted, covering every shape of decisions 3 to 7.
    2. Copy each `review.md` into the session's scratchpad and run the changed `/review-draft` on the copy, with the head of its old draft.
       - NOTE: `reviews/` is not touched, nothing reaches GitHub, and nothing private lands in this repo.
    3. Put each new comment next to the one I posted, in one local file.
    4. I say which ones I would still edit.
    5. When a kind of edit repeats, the skill's wording changes and those rounds run again.
12. No PR: the work ships as commits on `main`.
    - The comment rules and the judge go in one commit, since the old judge fails every comment the new rules ask for.
    - That commit comes after the test of decision 11, with the wording I accepted.
