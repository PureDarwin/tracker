# Later

Work with no release yet, in priority order. All of it happens on the `unstable` branch.

### Video in Web, decoded on the CPU

- **Area:** browser
- **Status:** in progress, first priority
- **Where:** branches `media` (16 commits), `media-audio` (8), `media-codecs` (10)
- **Owner:** Vali, agent-assisted

GStreamer, a decoders-only LGPL FFmpeg and gst-libav, and WebKitGTK with GStreamer video and Media
Source Extensions. Builds, hasn't run on PureDarwin yet. Next: a `wayland` image from `media`, local
files with `gst-launch`, a `<video>` element in Web, video drawing on the Wayland desktop, then
YouTube. Web Audio is off: WebKitGTK's Web Audio on Darwin wants Accelerate.

### The JavaScript JIT in Web

- **Area:** browser
- **Status:** in progress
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
- **Status:** open, for anyone who wants it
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

This task stands on its own: it doesn't wait for the Metal IR proposal below.

### Proposal: a Metal-oriented IR for airjitd

- **Area:** graphics
- **Status:** proposal, long term
- **Where:** src/Tools/airjitd, mslc
- **Owner:** nobody yet

A separate architectural project, much larger than the OpenGL parity task above and not a
prerequisite for it. Our own Metal-oriented IR, not LLVM, would hold shader semantics, resource
handling and lowering in one place, with Vulkan, OpenGL and possibly CPU backends lowering from it.
That cuts duplicated work and makes new backends easier.

The constraints:

- No lowest common denominator. The IR must not flatten everything to what both Vulkan and OpenGL
  can do. Each backend keeps access to its native capabilities and optimizations.
- Vulkan is the reference implementation. It must not regress to accommodate OpenGL: same
  correctness and the same speed or better, proven on the Metal test suite and apps before the
  Vulkan path moves onto the IR.
