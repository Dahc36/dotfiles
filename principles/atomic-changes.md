---
name: atomic-changes
tags: [code]
---

# Atomic changes

A change is reviewed, released and reverted as one unit.
Everything in it is read as serving the one purpose it states.

## A fix that reaches past the change is a change of its own

A problem can be there before a change and only be touched by it.
When fixing it reaches past what the change edits, the fix goes in a change of its own.
Folded in, it widens the review to code the change is not about.
It is also released and reverted along with something else.
