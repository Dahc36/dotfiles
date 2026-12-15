# quality-hunt hunts what is wrong, as /review does

## Facts

- `/quality-hunt` counts as a harm a reader's work, a maintainer's work and a mistake.
  - `/review` counts no mistake.
  - The mistake is an edit someone may make later, and what goes wrong when they do.
  - It came in with `fed50c4`, and `617f13d` narrowed it to an edit the code invites.
- `/review` sets a bar the hunt lacks: "This prevents bad code; it does not improve fine code."
  - The hunt lists "could be simpler" as a problem of its own.
- `/review` has a finding only when the concrete better version is given.
  - A hunt finding proposes no fix.
- `/review` lets a principle name the why and never applies one mechanically.
  - The hunt's principles subagent reports every break of a principle as a candidate.
- The hunt's kill is hard to pass:
  - A mistake is spared only by what fails when the edit is made.
  - An explanation never spares the work.
- `/quality-squash` weighs its fix the same way, so the fix of a mistake is a new check.
  - Its fix also "makes whole the promise the finding touches, not only the edit the finding names".
  - It turns a harm that was there at the beginning of the range into an ask.
  - It describes a finding as carrying "no fix proposed".
- `/align-flow` repeats the hunt and the squash over the whole change until a round adds no commit.
  - Each round hunts the commits the round before it added.
- The findings a recent run left all rest on something that has not happened:
  - a destination added later with no test row
  - a route folder moved later
  - a dependency upgraded later
- Each of them ended as an ask for a change outside the range.

## Decisions

- The mistake goes as a harm.
  - A harm is a reader's work or a maintainer's work, as in `/review`.
- A quality problem takes `/review`'s definition and its bar:
  - It is code or documentation that, as it is, will be hard to understand, follow or maintain.
  - The hunt prevents bad code; it does not improve fine code.
  - "Could be simpler" and "invites a mistake" go from the definition.
- Work that waits on an event counts by whether anyone has to choose the event:
  - It counts when the code will meet the event with nobody choosing it, like a dependency upgrade.
  - It is killed when the event takes a decision nobody has made, like moving a folder.
- A candidate survives only when its kill finds a better version.
  - It is killed when no version spares the work without bringing other work.
  - A survivor carries the better version as evidence that one exists.
  - `/quality-squash` still chooses its own fix on its grounds.
- A harm that is the same at the beginning of the range is killed.
  - A harm the range made worse counts for the part the range added.
- The principles subagent stays, with a narrower report:
  - It reports a break only when it states the harm as a reader's work or a maintainer's work.
  - A break with neither is not reported.
- An explanation still leaves the work, as the kill weighs it today.
- `/quality-squash` changes in the same work, and only so:
  - The line on how a mistake is spared goes.
  - The lines on making whole the promise a finding touches go.
  - The ask for a harm that was there at the beginning of the range goes.
  - A finding carries a better version as evidence, and the squash is not bound to it.
- `/align-flow` stays as it is.
- The work ships with no PR, as commits on `main`:
  - `/quality-hunt` first.
  - `/quality-squash` after it, since its edits follow from a finding that carries a better version.
