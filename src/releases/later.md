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

