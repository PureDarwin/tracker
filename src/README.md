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
| [2026.12.1](releases/2026.12.1.md) | The first maintenance release |
| [2026.12.2](releases/2026.12.2.md) | The second maintenance release |
| [Maintenance Releases](releases/maintenance.md) | Fixes planned for a 2026.12 maintenance release, not yet a specific one |
| [2027.1](releases/2027.1.md) | The next monthly release |
| [Later](releases/later.md) | Work with no release yet, in priority order |
| [Proposals and Ideas](proposals.md) | Ideas not scheduled yet, with the approaches already tried |
| [History](history.md) | What each release finished, and what was still in progress |
| [Test Hardware](hardware.md) | The machines on the test bench and what each one checks |

This list isn't complete. Work is added as it's found, during testing and from reports, and we try
to keep it up to date. Deciding where a bug goes happens as it's found too: many are fine to wait
for a maintenance release, but some can't. The ext4 stall Firefox exposed, where one app writing to
a USB stick froze the whole desktop, became a 2026.12 blocker the day it was found.

That isn't scope creep. Scope creep is optional work growing a release. A showstopper found late
changes what counts as a releasable system, so the release waits for it. Optional work found late
goes on a later release page instead.

New work after the 2026.12 release candidate goes on the `unstable` branch, which merges into
`main` once 2026.12 is tagged.

The `unstable` branch doesn't follow the tracker the same way: it takes whatever works. A release is
cut by pinning it to a commit on `unstable`, then cherry-picking what else makes sense, so the
tracker says what a release is meant to contain rather than mirroring the branch.

Old releases aren't maintained. Releases are tagged where possible and where it makes sense, but
fixes, security fixes included, aren't backported to earlier versions: the fix is to update to the
newest release. There aren't enough core maintainers to review and backport fixes into older
releases and keep that going.
