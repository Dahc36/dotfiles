---
name: opt-outs-keep-the-old-behaviour
tags: [code]
---

# Opt-outs keep the old behaviour

A change can flip a default for everything at once and keep a temporary list of what is not converted yet.
The list is what lets the flip ship before every owner has done their part.

## An opt-out restores the old behaviour completely

What is listed behaves exactly as it did before the flip.
An opt-out that restores only part of it leaves listed code broken, and the flip has to fix it.

## The flip touches nothing it does not own

Nothing on the list changes until its owner converts it.
So the flip needs no review from those owners, and no file is touched twice.
