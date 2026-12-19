# Later

Work with no release yet, in priority order. All of it happens on `main`.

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

airjitd runs Metal work on Vulkan first, the reference for performance and correctness, then on the
CPU. Since 2026.12 the OpenGL executor runs only when forced with `AIRJITD_OPENGL`, because it's
behind in three ways, to be fixed in this order:

1. Correctness: some Metal work gives wrong results on it. Compare against Vulkan's output on the
   same Metal tests and apps.
2. Features: it doesn't cover everything the Vulkan executor does.
3. Speed, measured against Vulkan and the CPU executor.

Once it matches Vulkan it becomes a real fallback for GPUs with OpenGL but no usable Vulkan, and
goes back into the automatic order after Vulkan. It doesn't depend on the
[Metal IR proposal](../proposals.md).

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

### Update CONTRIBUTING

- **Area:** docs
- **Status:** planned
- **Where:** CONTRIBUTING.md, the documentation site
- **Owner:** Vali

CONTRIBUTING predates this tracker and the newer rules for pull requests. It should cover:

**Where to start.** Check this tracker and [Proposals and Ideas](../proposals.md) before starting
on something. An entry may already exist, with approaches that were tried and why they failed. Nix
packaging isn't the only way in anymore: most of what PureDarwin needs is packaged, and small
drivers and the built-in apps have plenty of approachable work.

**Claiming and contributing.** Claiming an entry, so others leave it to you, needs an established
contribution history. Anyone can contribute a fix without claiming anything, as long as someone
agrees to own the change first. For a sound, small change a reviewer can take that ownership and
adjust it as needed, so the contributor doesn't have to defend every line. nyg's MacBook Pro fixes
came in this way: nyg asked first whether pull requests were welcome, worked in a separate
repository, and asked in the issue whether an agent-driven pull request was okay.

**AI-assisted work.** PureDarwin isn't against AI, it asks for accountability. Every change needs
someone who stands behind it.

- Say roughly how much of the change an AI wrote and what it was used for: implementation,
  debugging, testing or commit messages. An estimate is fine.
- Don't submit a fully generated pull request without asking first. For a first contribution,
  don't generate it at all.
- Write review comments and replies yourself.
- Keep automated changes few and small enough to review in full. Large ones need an owner before
  review.
- Undisclosed automated pull requests aren't accepted.

### Archive the old documentation by release

- **Area:** docs
- **Status:** planned
- **Where:** the documentation site, `src/archive`
- **Owner:** nobody yet

All the documentation from PureDarwin's earlier years sits in one Archive section, because only a
handful of the old pages still apply. Splitting it by the release each page describes (Xmas, 17.4,
the Darwin 20 work) would make it clear which version a page is about. Most current pages change
little between releases, so they keep version-specific notes inline instead of being copied per
version. Hamish offered to work on this in July 2026, with a draft pull request for feedback.

### Atheros wireless

- **Area:** hardware, wireless
- **Status:** proposal
- **Where:** a new `PDFBSDath` on `PDFreeBSDKPI`, later ath10k and newer on `PDLinuxKPI`
- **Owner:** nobody yet

PureDarwin has no driver for Atheros cards. For the older ones, FreeBSD's `ath` driver is
permissively licensed and needs no proprietary firmware, so it can be ported the same way as `iwn`,
`rtwn` and `run`. The newer chips (ath10k, ath11k and later) need the Linux driver through
`PDLinuxKPI`, the way `iwlwifi` and `rtw89` work. Each driver's license gets checked before porting.
Suggested by Dio.

### Aquantia / Marvell AQtion Ethernet

- **Area:** hardware, networking
- **Status:** proposal
- **Where:** a new `PDFBSDaq` on `PDFreeBSDKPI`, next to `PDFBSDix`
- **Owner:** nobody yet

Aquantia (now Marvell) AQtion 2.5, 5 and 10 Gb Ethernet (AQC107, AQC111, AQC113 and others, common on
recent desktop boards and in Thunderbolt adapters) has no driver. FreeBSD's `aq(4)` saw new work in
2026Q3 (https://www.freebsd.org/status/report-2026-07-2026-09/aq/) and can be ported the same way as
`ix`. Its license and whether it needs firmware loaded from the host get checked before porting.
Suggested by Irate Phantasm.

### Broadcom BCM4360 wireless

- **Area:** hardware, wireless
- **Status:** planned
- **Where:** a new Broadcom wireless driver, which port it comes from is still open
- **Owner:** nobody yet

PureDarwin has no driver for Broadcom wireless, and Settings shows no wireless hardware on machines that
have only a Broadcom card. The BCM4360 (802.11ac, `14e4:43a0`) is in many 2013-2015 MacBook Air and
MacBook Pro models. The open drivers that exist cover other Broadcom chips: `brcmfmac` the
FullMAC ones, `brcmsmac` and `bwn` older SoftMAC ones. Which of them, if any, can drive the BCM4360,
and under which license, gets checked before choosing a port. Reported on a MacBook Air in
[issue 256](https://github.com/PureDarwin/PureDarwin/issues/256).

### ASIX AX88179 USB Ethernet (the original, not the AX88179A)

- **Area:** hardware, networking
- **Status:** proposal
- **Where:** a new USB Ethernet driver, FreeBSD's `axge(4)` is the likely port
- **Owner:** nobody yet

`PDUSBNCM` matches the AX88179A through its standard CDC NCM mode. The original AX88179 shares its USB
ID (`0b95:1790`) but only speaks ASIX's own protocol, so it needs a driver of its own. It's built
into many USB-C docks. FreeBSD's `axge(4)` drives it, its license gets checked before porting.
Reported in a docking station in [issue 256](https://github.com/PureDarwin/PureDarwin/issues/256).

### NTFS read and write

- **Area:** filesystems
- **Status:** proposal
- **Where:** Apple's NTFS kext ([apple-oss-distributions/ntfs](https://github.com/apple-oss-distributions/ntfs), `ntfs-168`)
- **Owner:** nobody yet

Reading and writing NTFS disks, for dual boot and external drives. Apple publishes its NTFS driver.
The kernel driver (`kext/`, about 54,000 lines by Anton Altaparmakov and Apple) is dual licensed,
3-clause BSD or GPL 2, so PureDarwin can take it under BSD. It has write code, but Apple's `mount`
tool always mounts read-only, and the driver drops to read-only when a volume needs it. Write
support was never reliable, so the plan is to improve the driver the way ext4 and APFS were: run
its code in userspace against disk images with a test harness, check every image with a reference
checker, and add NTFS to the crash harness (`tests/ext4-crash`), which loses and reorders writes
that weren't flushed yet. Writes get turned on only once those pass. Leave out `newfs/`: it comes from ntfs-3g and points at a license file that isn't in the
repository, so it's GPL. Formatting NTFS can wait or be written separately. macFUSE with ntfs-3g
isn't an option: macFUSE's kernel extension is proprietary now and ntfs-3g is GPL.

### Firefox's window has no close, minimize and zoom buttons

- **Area:** frameworks, apps
- **Status:** planned, size not known yet
- **Where:** AppKit's NSWindow titlebar (full-size content view, transparent titlebar, standard window buttons)
- **Owner:** nobody yet

Firefox draws its tabs into the titlebar area: it asks for a full-size content view and a transparent titlebar,
and expects AppKit to keep drawing the standard window buttons on top of its own content in the top left. In
2026.12 nothing shows there once Firefox's content is layered over the titlebar, so the window can't be closed,
minimized or zoomed with the mouse. AppKit should keep the close, minimize and zoom buttons above the content in
that mode, and honour `standardWindowButton:` placement and hiding for apps that move or hide them. Other apps
with unified toolbars or tabs in the titlebar will need the same.

### SMJobBless and AuthorizationExecuteWithPrivileges

- **Area:** frameworks, security
- **Status:** planned, needs code signature checks first
- **Where:** ServiceManagement (`SMJobBless`, `SMJobRemove`), Security (`AuthorizationExecuteWithPrivileges`), pdauthd, launchd
- **Owner:** nobody yet

Both are stubs that always fail, so apps that install a privileged helper or copy themselves into
/Applications with it (Firefox's install from its disk image, updaters) can't. Since 2026.12.1 pdauthd refuses
`com.apple.ServiceManagement.blesshelper` and `system.privilege.admin` without showing a dialog, so nobody types
a password for nothing. A real SMJobBless copies the helper into /Library/PrivilegedHelperTools, writes and
loads its launchd job, and checks that the helper and the app are signed by the same developer
(SMPrivilegedExecutables and SMAuthorizedClients). That check needs a code signature engine PureDarwin doesn't
have yet; without it SMJobBless would run any tool as root behind one password prompt. When this lands, take
the rights out of pdauthd's refused list.

### Smarter wireless access point selection

- **Area:** hardware
- **Status:** planned
- **Where:** `wifiutil` (`pdwifi.c`), the net80211 join path
- **Owner:** nobody yet

2026.12 joins the strongest access point from the last scan first, and if that fails lets the kernel
pick, which can still try far access points that never answer, about 20 to 30 seconds each. On a
mesh or multi-radio network with one name that adds up. Next: try the other access points in order
of signal, then choose by band preference, channel congestion, connection history and roaming
hysteresis.

### DTrace: the kernel binary warning and fbt coverage on arm64

- **Area:** tools
- **Status:** planned
- **Where:** libdtrace `dt_module.c` (`dtrace_kernel_path`), fbt on arm64
- **Owner:** nobody yet

Every dtrace run prints "failed to retrieve the kernel binary, the module cache will not be
updated", because libdtrace can't find the kernel file to read its type information from. Probes
work, but scripts that use kernel types can't. Point it at the kernel inside the kernel collection.
Separately, fbt on the X13s offers about 13,000 probes but skips some functions, for example
`vn_open_auth` and `vn_stat`. Find which prologues the arm64 fbt doesn't recognise. syscall, fbt
and pid were all tested on the X13s for 2026.12 and fire.

### Web.app draws on the CPU even with a GPU driver

- **Area:** apps, graphics
- **Status:** planned
- **Where:** Web.app, WebKitGTK's compositing
- **Owner:** nobody yet

Web was a late addition to 2026.12, and parts of a page are still drawn on the CPU even when amdgpu, i915
or nouveau gives the desktop GL. On a Ryzen 5 4500 with an RX 6600 that was enough to load the whole
machine. Wire up WebKitGTK's GPU compositing where a GL driver is running, and keep the CPU path for
machines without one. Web's page rendering also looks poor beyond the speed, and it stutters on a
virtio-gpu VM with Venus, so check the result as well as the frame rate.

### Pale Moon based browsers don't start: no CoreUI

- **Area:** frameworks, app compatibility
- **Status:** planned, cause found
- **Where:** nothing yet, a new `CoreUI.framework` in PrivateFrameworks
- **Owner:** Vali

Phantom Satellite 35.0.3 ([#274](https://github.com/PureDarwin/PureDarwin/issues/274)), a Pale Moon
fork, stops before it starts: its `XUL` links `/System/Library/PrivateFrameworks/CoreUI.framework`,
which PD doesn't have. It uses one function, `CUIDraw`, which UXP's native theme code calls to draw
controls. Firefox no longer links CoreUI, which is why it launches. compat-ci's symbol check on the
whole app finds more that would stop it the same way: `CoreSymbolication` in PrivateFrameworks (PD
builds one for DTrace but doesn't ship it there), and 30 symbols PD doesn't export. AppKit print and
speech keys (8), `CGContextSetCompositeOperation` and three private CGS window calls (4), Carbon events
and HITheme menu drawing (7), and CoreServices aliases, handles and Launch Services (11). Fix: a CoreUI with `CUIDraw`, first drawing nothing so the browser loads and shows what it
needs next, then mapping its widget requests (push buttons, scroll bars, checkboxes and the rest)
onto PD's theme parts through `NSInterfaceTheme`. The call's layout comes from Mozilla's and WebKit's
public CoreUI headers (MPL and BSD).

### macOS command-line tools

- **Area:** userland
- **Status:** planned, in progress
- **Where:** `nix/pkgs/base/toybox.nix`, `src/Userspace/shell_cmds`, `text_cmds`, `system_cmds`, the full image's package list, new PD tools
- **Owner:** nobody yet

A check of about 300 commands macOS ships, run on the 2026.12.1 full image, found many missing. Install
scripts and build systems call them, so failures look like app bugs. In order of cost:

1. Enable or ship what PD already builds: more toybox applets (od, hexdump, base64, install, nproc, tac,
   chgrp, cpio, zcat, top, uptime, w, who, groups, cal), the missing /bin/nc link (toybox builds nc, only
   /bin/netcat is linked), and perl in the full image. PD mixes toybox with standalone tools on purpose, nl
   and fold already ship that way.
2. Apple's open-source command sets, partly built already: column, fmt, pr, join, col, ul, vis, unvis,
   chflags, su, crontab, at, bc, dc, script, units, finger, Apple's top.
3. Small PD tools on frameworks PD has: defaults, plutil, PlistBuddy, xattr, pbcopy, pbpaste, afplay, logger,
   log, scutil --get, screencapture, system_profiler, caffeinate, ditto, codesign and spctl (verify, display,
   ad-hoc signing).
4. Bigger: man (mandoc and the pages), diskutil, sips, textutil, dig, nslookup, host, rsync (OpenBSD's ISC
   openrsync, which macOS ships as rsync), lldb, atos, osascript.

Tools PD ships should also behave like Apple's where scripts depend on it. First, swap toybox's sed, stat,
date and xargs for Apple's versions: `sed -i '' ...` leaves the file unchanged (toybox reads '' as the
script), `stat -f %z` means file system info, and `date -j -f`, `date -v` and `xargs -J` are unknown options.
toybox's sort has no -h either. ls stays on toybox, its -G, -@ and -O flags are missing but rarely scripted.

Done so far: the nc link, shasum, defaults, plutil and top, and lspci and ip (f10d5bb59). The toybox
applets above, perl and the rest of the list are still missing.

### Pick a refresh rate and force GPU clocks

- **Area:** graphics, drivers
- **Status:** planned
- **Where:** `pd_amdgpu_fb.c` (pdfb_mode), the amdgpu patch (device init)
- **Owner:** nobody yet

`pdfb_mode=WWWWHHHH` picks a size and takes the first listed mode of it, usually the highest refresh rate.
Some monitors (a Samsung Odyssey G6) flicker at that rate, and on Linux needed a custom mode. Add
`pdfb_refresh=<Hz>` to pick the listed mode of that rate, and later custom modes in a Displays pane. Also
an `amdgpu_perf=high` boot argument that calls `amdgpu_dpm_force_performance_level(AMD_DPM_FORCED_LEVEL_HIGH)`
after init, the same as Linux's power_dpm_force_performance_level, for checking whether a slow desktop is
clocks: the SMU does come up on a 7800 XT (smu_13_0_10), so the card should already raise its clocks.

### DNS over IPv6, and the IPv4 server going missing

- **Area:** networking
- **Status:** planned, cause found
- **Where:** mDNSResponder's Posix build (`HAVE_IPV6`), IPConfiguration and IPMonitor
- **Owner:** nobody yet

In a QEMU VM resolv.conf once held only `nameserver fec0::3`, and nothing resolved although the network
worked. mdnsd reads resolv.conf but is built without `HAVE_IPV6`, so it skips IPv6 servers and has none
left. `7eef05666` on `main` makes the parser accept IPv6 servers, but it only takes effect once mdnsd is
built with `HAVE_IPV6=1`, which upstream's Posix build does by default. That turns on all of mdnsd's IPv6
code, IPv6 multicast for mDNS too, so it needs its own test round: a fec0::3-only resolv.conf, a boot with
IPv6 off, and mDNS on a real network. Separately, why DHCP's 10.0.2.3 went missing that once is not
reproduced: in later boots both servers were always there. Also add `scutil` and a lookup tool (`dig`,
`host` or `dns-sd`) to the images, so DNS can be checked on a running system.
