# PureDarwin Tracker

What's planned for which release, what blocks the next one, and where each piece of work stands.
The [roadmap](https://puredarwin.org/handbook/roadmap.html) in the documentation says where
PureDarwin is going. This tracker is the working list behind it.

Releases come monthly, with maintenance releases in between when there are fixes to ship. Each
entry says whether it is **committed** (the release waits for it), **planned** (it moves to the next
release if it isn't ready) or a **proposal** (not scheduled), and how far along it is. See
[How to read an entry](statuses.md).

| Page | What's on it |
| --- | --- |
| [2026.12](releases/2026.12.md) | The release being finished, and what still blocks it |
| [2026.12.1](releases/2026.12.1.md) | The emergency release for release-day problems |
| [2026.12.2](releases/2026.12.2.md) | The second maintenance release |
| [2026.12.3](releases/2026.12.3.md) | The third maintenance release |
| [Maintenance Releases](releases/maintenance.md) | Fixes planned for a 2026.12 maintenance release, not yet a specific one |
| [2027.1](releases/2027.1.md) | The next monthly release |
| [Later](releases/later.md) | Work with no release yet, in priority order |
| [Proposals and Ideas](proposals.md) | Ideas not scheduled yet, with the approaches already tried |
| [History](history.md) | What each release finished, and what was still in progress |
| [Test Hardware](hardware.md) | The machines on the test bench and what each one checks |

## Keeping this list

The list isn't complete. Work is added as it's found, in testing and from reports, and we try to
keep it current. Each bug gets its place when it's found: most can wait for a maintenance release,
but a showstopper can't. The ext4 stall Firefox exposed, one app writing to a USB stick freezing the
whole desktop, became a 2026.12 blocker the day it was found.

That isn't scope creep. Scope creep is optional work growing a release. A showstopper found late
changes what counts as a releasable system, so the release waits for it. Optional work found late
goes on a later release page instead.

## Branches and older releases

All work happens on `main`, which is what "unstable" means: builds of `main` are the unstable
builds, and it takes whatever works. A release is cut by pinning a commit on `main` and
cherry-picking what else makes sense, so the tracker says what a release is meant to contain, not
what the branch holds.

Old releases aren't maintained. Releases are tagged where it makes sense, but fixes, security fixes
included, aren't backported: the fix is to update to the newest release. There aren't enough core
maintainers to review and backport into older releases and keep it up.
