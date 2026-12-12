# Later

Work with no release yet, in priority order. All of it happens on the `unstable` branch.

### Video in Web, decoded on the CPU

- **Area:** browser
- **Status:** planned, in progress, first priority
- **Where:** branches `media` (16 commits), `media-audio` (8), `media-codecs` (10)
- **Owner:** Vali, agent-assisted

GStreamer, a decoders-only LGPL FFmpeg and gst-libav, and WebKitGTK with GStreamer video and Media
Source Extensions. Builds, hasn't run on PureDarwin yet. Next: a `wayland` image from `media`, local
files with `gst-launch`, a `<video>` element in Web, video drawing on the Wayland desktop, then
YouTube. Web Audio is off: WebKitGTK's Web Audio on Darwin wants Accelerate.

### The JavaScript JIT in Web

- **Area:** browser
- **Status:** planned, in progress
- **Where:** a local worktree, not pushed yet
- **Owner:** Vali, agent-assisted

JIT and WebAssembly on, x86_64 only. A two-line patch keeps an Apple private header out of the GTK
build. Not built, booted or benchmarked yet. WebAssembly adds to the web process's attack surface,
so WebKitGTK security updates matter more once this ships.

### DNS and static IP addresses in Settings

- **Area:** desktop
- **Status:** planned
- **Where:** Settings, Network
- **Owner:** nobody yet

Setting DNS servers and a static IP address, netmask and router for each interface from Settings,
instead of only from the command line with `ipconfig` and `netsetup`.

### Audit: what Settings can do that the command line can't, and the other way round

- **Area:** desktop
- **Status:** planned
- **Where:** Settings, `wifiutil`, `ipconfig`, `netsetup`, `pdres` and the other system tools
- **Owner:** nobody yet

A list of every setting that can only be changed from the command line, or only from Settings, so
that each one can be reached both ways or has a reason not to.


### airjitd's OpenGL backend on par with Vulkan

- **Area:** graphics
- **Status:** planned, open to anyone who wants it
- **Where:** src/Tools/airjitd (the OpenGL executor), select.c
- **Owner:** nobody yet

airjitd runs Metal work on Vulkan first, the reference for performance and correctness, and on the
CPU second. The OpenGL executor is behind on three counts, so since 2026.12 it runs only when forced
with AIRJITD_OPENGL:

- Correctness: some Metal work produces wrong results on it today. Those must be found and fixed
  first, checked against Vulkan's output on the same Metal test suite and apps.
- Features: it doesn't cover everything the Vulkan executor does. Fill in the missing Metal
  features so the same apps and tests run on both.
- Speed: only after the first two, measured against Vulkan and the CPU executor.

This is real work, not a tuning pass. Once it matches Vulkan, it can be a fallback on hardware with
OpenGL but no usable Vulkan, like older GPUs, and go back in the automatic order after Vulkan, above
or below the CPU depending on the measurements.

This task stands on its own: it doesn't wait for the [Metal IR proposal](../proposals.md).

### Screen streaming and remote control, for test automation

- **Area:** testing
- **Status:** planned
- **Where:** nothing yet, likely the compositor (neuswc) plus a small service
- **Owner:** nobody yet

Stream a PureDarwin machine's screen over the network and control it remotely, keyboard and mouse,
so hardware tests can be scripted instead of needing someone at the machine. Today a hardware test
means someone watching the screen and clicking, with phone photos and videos or HDMI capture cards
on the test hosts, and the VM tooling doesn't reach real hardware. The test bench is large and
testing takes a long time even with the rest automated.

It needs to work from the compositor, so it sees exactly what the screen shows, with input injected
the same way a real keyboard and mouse arrive, and to be off unless explicitly enabled.

### CONTRIBUTING: point new contributors at the tracker

- **Area:** docs
- **Status:** planned
- **Where:** CONTRIBUTING.md in the PureDarwin repository, the documentation site
- **Owner:** Vali

The tracker is now the project's policy for what's committed, planned or a proposal, with what was
tried for each. CONTRIBUTING should say so: before starting something, check the tracker and the
[Proposals and Ideas](../proposals.md) page for an entry, including the approaches already tried and
why they failed. And Nix packaging is no longer the only place to start: small drivers and the
built-in apps have plenty of approachable work, and most of what PureDarwin needs is already
packaged.

Keep claiming a task separate from contributing a fix:

- **Claiming** an entry, so it shows as yours and others leave it to you, needs an established
  contribution history.
- **Contributing** without owning the change is fine, as long as someone agrees to own it first: a
  reviewer takes ownership upstream, adjusting it as needed, when the idea is sound and the change
  is small enough to review and own properly. The contributor then doesn't have to be able to
  defend every line. That is how nyg's MacBook Pro fixes came in, starting with the 4K-sector disk
  fix in xnu-loader: nyg worked in a separate repository, asked first whether the pull requests
  would be welcome, and asked in the issue whether an agent-driven pull request was okay.

This isn't against AI. It's accountability, with explicit limits on automation. AI disclosure is a
description, not a yes or no. Every change needs someone who owns it, so a flood of generated pull
requests can't arrive with nobody able to review or stand behind them:

- Say roughly how much of the change an AI wrote, and what it was used for: implementation,
  debugging, testing, commit messages. An estimate is fine. Using it for commits, testing or
  debugging is fine, it just needs saying.
- A pull request must never be generated in its entirety without permission asked beforehand. For
  a first contribution, don't generate the pull request at all.
- Comments and replies in the review should come from you, not a model.
- Automated changes are acceptable in low volume, each small enough for a person to review in full.
  Large ones need an owner before they're reviewed.
- Undisclosed automated pull requests aren't accepted.
