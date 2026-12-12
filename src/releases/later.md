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
- **Contributing** needs nothing of the kind. Anyone can open a pull request with a fix, whether
  or not the entry is claimed. A reviewer can take ownership of it upstream, adjusting it as needed,
  when the idea is sound and the change is small enough to review and own properly. The
  contributor then doesn't have to be able to defend every line. That is how nyg's MacBook Pro
  fixes came in, starting with the 4K-sector disk fix in xnu-loader.

Automated and AI-assisted pull requests are accepted within limits. Every change needs someone who
owns it, the contributor or a reviewer, and the ownership rule above exists so that a flood of
generated pull requests can't arrive with nobody able to review or stand behind them. So:

- Say that a pull request was generated or assisted, and be honest about how: roughly how much of
  the change the AI wrote, and what you used it for (writing code, debugging, tests, commit
  messages). A best estimate is fine. Using it only for commit messages or testing is fine too, it
  just needs saying. Undisclosed automated pull requests aren't accepted.
- Keep each one small enough for a person to review in full.
- Large generated changes need an owner who has contributed before, or a reviewer who agrees to
  own them, before they're reviewed.
