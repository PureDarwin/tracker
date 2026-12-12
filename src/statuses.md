# How to read an entry

Every entry has a **Status** line in two parts: how firmly it's promised, then how far along it is.

## How firmly it's promised

| Word | Meaning |
| --- | --- |
| **committed** | Will be fixed for that release. The release waits for it. |
| **planned** | Meant for that release, and worked on for it. If it isn't ready, it moves to the next one. |
| **proposal** | An idea, not scheduled. Lives on the [Proposals](proposals.md) page until someone takes it on and it becomes planned. |

## How far along it is

| Word | Meaning |
| --- | --- |
| *(nothing)* | Not started. |
| **investigating** | The cause isn't known yet. |
| **in progress** | Someone is working on it. |
| **merged** | The fix is on `main`, waiting for testing on real hardware. |
| **waiting for testers** | Needs hardware we don't have on the bench. |
| **done** | Fixed and tested. Moves to the [History](history.md) page with the release it shipped in. |

So `committed, merged` is a release blocker whose fix only needs testing, and `planned, investigating`
is work meant for that release whose cause isn't found yet.

## What was tried

An entry that has been worked on lists the approaches tried, under **Tried**, with what each one did
and why it was kept or dropped. A dropped approach stays listed so nobody tries it again without
knowing why it failed.
