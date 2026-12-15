# quality-squash closes findings that carry a better version

## Facts

- `/quality-hunt` counts as a harm a reader's work or a maintainer's work, and no mistake.
  - It kills a harm that is the same at the beginning of the range.
  - Its finding carries a better version, as evidence that one exists.
- `/quality-squash` spares a harm the hunt does not count:
  - "A mistake is spared only by what fails when the edit is made", so the fix of a mistake is a new check.
  - Its fix also "makes whole the promise the finding touches, not only the edit the finding names".
- It turns a harm that was there at the beginning of the range into an ask.
- It describes a finding as carrying "no fix proposed".
- `/align-flow` repeats the hunt and the squash over the whole change until a round adds no commit.
  - Each round hunts the commits the round before it added.

## Decisions

- `/quality-squash` changes only so:
  - The line on how a mistake is spared goes.
  - The lines on making whole the promise a finding touches go.
  - The ask for a harm that was there at the beginning of the range goes.
  - A finding carries a better version as evidence, and the squash is not bound to it.
    - It still chooses its own fix on its grounds.
- `/align-flow` stays as it is.
- The work ships with no PR, as a commit on `main`.
