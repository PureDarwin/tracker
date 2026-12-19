# How to read an entry

Every entry has a **Status** line in two parts: how firmly it's promised, then how far along it is.

## How firmly it's promised

| Status | Release obligation |
| --- | --- |
| **committed** | Blocks the release |
| **planned** | Can move to a later release |
| **proposal** | No scheduled release, see [Proposals and Ideas](proposals.md) |

## How far along it is

| Word | Meaning |
| --- | --- |
| *(nothing)* | Not started. |
| **investigating** | The cause isn't known yet. |
| **in progress** | Someone is working on it. |
| **merged** | The fix is on `main`, waiting for testing on real hardware. |
| **waiting for testers** | Needs hardware we don't have on the bench. |
| **done** | Fixed and tested. Moves to the [Completed](completed.md) page, under the release it ships in. |

The two parts combine, so the same progress can mean different things: `committed, merged` is a
fix on `main` that the release waits on until it's tested, while `planned, merged` is a fix on
`main` that moves to the next release if testing isn't done in time.

## What was tried

An entry that has been worked on lists the approaches tried, under **Tried**, with what each one did
and why it was kept or dropped. A dropped approach stays listed so nobody tries it again without
knowing why it failed.

## Where a new report goes

A new bug report goes to [Maintenance Releases](releases/maintenance.md) first, not to the next
release. It moves to a numbered release when someone takes it on, or when it blocks that release.
A release page then lists only work someone is doing or a release is waiting on, so it stays
small enough to finish.
