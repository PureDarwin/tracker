# Completed

Finished work, with the entry it had on its release page. Newest release first. An entry moves
here once its status is done. [History](history.md) sums up what each release finished.

## 2026.12.2

### Hardware video decode

- **Area:** graphics
- **Status:** done, on NVIDIA and VirtIO
- **Where:** VideoToolbox (`vt_hwdec.h`, `vt_vaapi.c`, `vt_vulkan.c`), `pdvideod`, `pdnvdec`,
  commits 404138d76, 1bce6d369 and f79ff90e1
- **Owner:** Vali

Decoding video on the GPU, behind VideoToolbox. VideoToolbox hands compressed frames to `pdvideod`
and turns the decoded NV12 frames into CGImages. NVIDIA cards decode through `libnvcuvid` and the
`pdnvdec` daemon, and amdgpu and radeon through Vulkan Video on RADV or through VA-API. Tested
and working on NVIDIA (a Quadro K620 through `pdnvdec`) and on VirtIO. Not yet tried on AMD through
Vulkan Video and VA-API, or on other NVIDIA generations.

### Firefox can't decode YouTube's audio through AudioToolbox

- **Area:** audio
- **Status:** done, tested by Vali
- **Where:** AudioToolbox (the format and converter APIs Firefox's AppleATDecoder uses), d19b962f1
- **Owner:** Vali

On YouTube, Firefox's audio decoder fails before playing anything:
`AppleATDecoder::GetInputAudioDescription` reports "Unable to get format info" (error 561213539),
retries several times, then gives up on the audio track. AudioToolbox doesn't answer the format
query Firefox makes for the stream's codec configuration, most likely `AudioFormatGetProperty`
with `kAudioFormatProperty_FormatInfo` or the format list for AAC or Opus. Find exactly which calls
fail, implement them, and check that the decoded audio is right. This is separate from the missing
audio output on AMD machines, where Firefox also reports `OpenCubeb() failed` because there's no
output device.

d19b962f1 on `main` implements `kAudioFormatProperty_FormatInfo` and the format list, and decodes compressed
audio in AudioConverter through libavcodec. Not yet tried with Firefox on YouTube.

### Audio distorts on loud passages: clipping at full scale

- **Area:** audio
- **Status:** done, tested by Vali
- **Where:** gain staging between the mixer, coreaudiod and RavynHDAudio's volume control, d39576219
- **Owner:** Vali, agent-assisted

Music sounded like it stuttered or repeated, at first taken for underruns. Testing (2026-12-14) in QEMU with
intel-hda into PipeWire showed it is clipping: the loud instrumental parts of a song broke up, and the same
song at half its level (ffmpeg `-af volume=0.5` into pcmplay) played flawlessly, with or without live decoding.
The engine's float to 16-bit conversion clamps correctly, so somewhere a gain above 0 dB pushes full-scale
material over: the mixer or coreaudiod applying more than unity gain or adding a stream twice, the volume
control's default or top step mapping past the codec's 0 dB step, or the host side. Find which, keep unity gain
as the loudest setting, and check the default output volume. A separate, smaller point: pcmplay keeps only
about a quarter of a second queued, which is thin for live input, and an underrun should give silence rather
than stale ring contents.

There may be a second bug: short replays of a fragment might still happen at half level, so an underrun
where the controller replays stale ring contents is suspected but not confirmed. If it holds up, look at the
engine following the ring with a polled timer (fWrapTimer) instead of the buffer descriptor IOC interrupt,
whether IOAudioFamily's erase head clears behind the play position, and pcmplay's thin queue. Test from a
pre-decoded file at half level, on the IdeaPad's ALC257 as well as QEMU.

d39576219 on `main` caps the volume control at the codec's 0 dB step, clamps coreaudiod's mix, lowers the
default volume to 0.75, erases played frames every 42 ms so an underrun plays silence, and gives pcmplay 12
buffers instead of 3. Not retested by ear yet.

## 2026.12.1

### Your own desktop picture

- **Area:** desktop
- **Status:** done, shipped in 2026.12.1
- **Where:** Settings' Desktop & Wallpaper pane, 6ba0c1134
- **Owner:** Vali

Settings' Desktop & Wallpaper pane picks any picture with Choose..., beside the bundled ones, with fill,
fit, stretch, centre and tile and a background colour. The built-in community wallpapers are their own
entry in [2027.1](releases/2027.1.md#community-wallpapers).

### Shells outside a login session start in the C locale

- **Area:** userland
- **Status:** done, shipped in 2026.12.1 (d9ffff882)
- **Where:** launchd's job setup (`src/Libraries/XPC/launchd/core.c`), loginwindow already sets LANG
- **Owner:** Vali

loginwindow gives a desktop session `LANG=en_US.UTF-8`, but anything launchd starts another way, such as
a root shell from another compositor or a daemon, gets no LANG, so foot warns that 'C' is not a UTF-8
locale and tools fall back to ASCII. The C.UTF-8 and en_US.UTF-8 locales are installed. launchd now
defaults LANG to en_US.UTF-8 for every job, and a LANG from the plist or the caller still wins.

### Pointer acceleration for relative mice

- **Area:** desktop, input
- **Status:** done, shipped in 2026.12.1
- **Where:** neuswc `pointer.c` acceleration curve (82050cbf2), Settings pointer speed slider (b2a60b7af)
- **Owner:** nobody yet

Relative mouse motion goes to the pointer 1:1, one count per pixel, with no acceleration curve, so a real
mouse feels very slow, most of all on large screens. Seen in QEMU with `usb-mouse` in
[#255](https://github.com/PureDarwin/PureDarwin/issues/255). Absolute devices such as `usb-tablet` aren't
affected. Add an acceleration curve for every relative mouse (USB, PS/2, virtio) and a speed setting that
Settings can expose, with a default that feels like other desktops.

### Metal's device calls itself "PureDarwin airjitd"

- **Area:** graphics, frameworks
- **Status:** done, shipped in 2026.12.1
- **Where:** the Metal framework's MTLDevice name, PureDarwin a1108a3ae
- **Owner:** nobody yet

`MTLDevice.name` reports "PureDarwin airjitd", the name of the Metal shader service, not a GPU. Firefox's WebGL
runs on ANGLE over Metal and reads the vendor from that name: "Couldn't sanitize Metal ANGLE renderer
\"PureDarwin airjitd\"" in its log, which leaves the GPU unknown and is the worst case for its block lists.
Seen under virtio-gpu, but it is the same on real GPUs. Report the underlying GPU instead: the host GPU Venus
names on virtio, and the name Mesa or libdrm's amdgpu.ids gives on real hardware, for example
"AMD Radeon RX 6600".

Seen again on 2026-12-14: with the unknown GPU, Firefox stops video playback with an error. Ship this together
with hardware video decode, airjitd already knows the Vulkan device it runs on and can report its name.

### Web.app doesn't quit properly

- **Area:** apps
- **Status:** done, shipped in 2026.12.1
- **Where:** Web.app, WebKitGTK's helper processes, 5aa63adcc
- **Owner:** nobody yet

Closing Web doesn't end it cleanly: the window or its processes stay behind. WebKitGTK runs separate web and
network processes, so likely those aren't told to exit, or Web doesn't quit when its last window closes. Find
what keeps running after the window closes, and make quitting end every process Web started.

### The loader waits on a boot failure

- **Area:** boot
- **Status:** done, in the loader
- **Where:** xnu-loader `efi_main`
- **Owner:** Vali

A failure before ExitBootServices returned to the firmware within a second, so the reason flashed past and the
boot menu came back, as on several Threadripper and AM5 machines. The loader now waits for a key first.

### Saving system settings with an administrator's password

- **Area:** apps
- **Status:** done on the branch
- **Where:** Settings, a root settings service, pdauthd's org.puredarwin.settings.system right
- **Owner:** Vali, agent-assisted

Choosing the GPU in Settings failed with "Could not write /Library/Preferences" for anyone but root. Settings
now asks an administrator and saves through a narrow root service. AMD GPUs also show their marketing name,
such as "AMD Radeon RX 6600", instead of a PCI device ID.

### arm64: the machine's name and cache sizes

- **Area:** kernel, arm64
- **Status:** done on the branch
- **Where:** xnu-loader SMBIOS model, PDArmPlatformExpert, xnu `cpuid.c`
- **Owner:** Vali, agent-assisted

ACPI arm64 machines showed `VirtualMac2,1`, and CPUs with FEAT_CCIDX such as the Snapdragon X Elite reported
nonsense cache sizes (a 768 byte L2). Machines now show their SMBIOS name, and the 64-bit cache geometry layout
is decoded.

### The command line and build tools in the `full` image

- **Area:** images
- **Status:** done on the branch
- **Where:** the `full` image's package list
- **Owner:** Vali

The image most people download had no curl, git, bash or build tools. It now has the same set as `wayland`:
curl and git with their certificates, the editors, make, cmake, meson, the autotools and Python, with a larger
root to fit.

### Sound on AMD laptops

- **Area:** hardware
- **Status:** done on the branch
- **Where:** RavynHDAudio
- **Owner:** Vali, agent-assisted

AMD's HD Audio controller (1022:15e3) is matched, outputs come from each pin's default configuration, and the
headphone jack switches between headphones and the speaker. Tested on an IdeaPad with a Realtek ALC257. HDMI
audio and the headset mic are in [2026.12.2](2026.12.2.md).

### Shutdown and restart messages on screen

- **Area:** graphics
- **Status:** done on `main`, tested in virtual machines
- **Where:** `pdwm` (9f34dff90), IOGOPFramebuffer, IOVirtIOGPU, PDDRMFramebuffer and IOFramebuffer
  (21e46be20)
- **Owner:** Vali, agent-assisted

Once the desktop has started, the screen kept its last frame during shutdown instead of handing
the display back to the text console. The compositor now stops on SIGTERM and gives the display
back, and the framebuffer drivers restore the text console at the first shutdown message, before
the kernel prints anything. Tested with the firmware framebuffer and virtio-gpu, for both
shutting down and restarting. The DRM path (i915, amdgpu, nouveau, msm) builds but hasn't run on
real hardware. Logging out without shutting down still leaves the old boot text frozen on a
virtio-gpu screen.

### Resizing from a top corner flickers

- **Area:** desktop
- **Status:** done on `main`, tested in a virtual machine
- **Where:** neuswc (766d805a2), WindowServer (9b0805a48)
- **Owner:** Vali, agent-assisted

2026.12 fixed the window running away off the screen when dragged by its top-left or top-right
corner (76d923ca1). It still isn't smooth like the bottom-right corner: for a frame the taller
window shows at its old position, growing downward, and then snaps up into place. The compositor
moves the window as soon as the larger buffer arrives, so the stray frame likely comes from the
app side, a buffer presented before its configure is acknowledged or two commits per step.
Capture it frame by frame in a VM to find which, then make the size and position change land in
the same frame.

Fixed: the frames showed the stray frame came after the button was released, from buffers that
arrived late for the last configures, which neuswc placed with the top-left fixed. neuswc now
keeps the window anchored until the app commits the size it was last asked for, and WindowServer
answers each configure with one commit of the new size instead of two.

### The project's WebAssembly build checks fail

- **Area:** build
- **Status:** done on `main`, both checks pass
- **Where:** `nix/wasm.nix`, Foundation, AppKit, LaunchServices, CoreFoundation (cd26b58e5)
- **Owner:** Vali, agent-assisted

`web-check` and `web-check-gl` build Foundation and AppKit for the browser, and both stopped
building in December as the native code moved on. 2026.12 shipped with this noted, since nothing
in the images uses that build. They build again, and the last runtime failure was CoreFoundation
no longer recognizing its own objects after libobjc2 gave them a hidden class for `@synchronized`.
The same fix keeps retain and release on CF's path for those objects on every platform.

### The `full` image prints nothing on the serial port after the loader

- **Area:** images
- **Status:** done on `main`
- **Where:** the `full` and Secure Boot images' boot-args (aa67e209b)
- **Owner:** Vali

The `full` and Secure Boot images leave `serial=3` out of their boot-args, so after the loader
jumps to the kernel nothing more goes to the serial port and there's no shell there. The desktop
comes up normally. The test harness now copes with it, but the images should match `wayland` and
`nvidia-580`, which set `serial=3`. They do now, and the `full` image reaches the serial shell.

### arm64 doesn't find its disk in UTM

- **Area:** hardware, arm64
- **Status:** done on `main`, tested in QEMU
- **Where:** xnu-loader (`pd-ecam`), PDArmPCI (1181377be), the lock bump (57bcc7cf1),
  [#253](https://github.com/PureDarwin/PureDarwin/issues/253)
- **Owner:** Vali, agent-assisted

The arm64 image stalled waiting for its root disk in UTM. PDArmPCI guessed where QEMU's PCI
configuration space was from the CPU's address size, and UTM can start the machine with
`highmem=off`, which moves it below 4 GiB. The loader now passes the real address from the
firmware's device tree, or from ACPI's MCFG table when the firmware has no device tree, and
PDArmPCI uses it. Tested in QEMU with `highmem=off` and `highmem=on`. Not yet tested in UTM itself.

### More Realtek wireless cards in rtw89

- **Area:** hardware, wireless
- **Status:** done on `main`, untested on hardware
- **Where:** `PDFBSDrtw89` (a48dfb4ec, 61a2dac55)
- **Owner:** Vali

rtw89 drove only the RTL8852BE and RTL8852CE. It now also builds and matches the RTL8852BE-VT
(8852BT, `10ec:b520`), the RTL8851BE, the RTL8852AE, the RTL8852BE's second ID (`b85b`) and the
RTL8922AE, each with its firmware. None of them has run on real hardware yet. The RTL8922AE is a
802.11be card, and net80211 has no 802.11be, so it can at best connect at 802.11ax or older.

### Realtek rtw88 wireless

- **Area:** hardware, wireless
- **Status:** done on `main`, untested on hardware
- **Where:** `PDFBSDrtw88` (a023d721e, eff25280b)
- **Owner:** Vali, agent-assisted

A new kext for Realtek's rtw88 PCIe cards, from FreeBSD's copy of the driver (every file dual
licensed GPL-2.0 or BSD-3-Clause, used under BSD), loaded from the auxiliary kernel collection with
its firmware in `/Library/Firmware/rtw88`. It covers the RTL8822BE, RTL8822CE, RTL8821CE and
RTL8723DE. The `full` image builds and boots with it, but none of these cards has been tried yet.
The RTL8814AE is left out because its driver needs LinuxKPI's USB support even on PCI.

## 2026.12

### Disk images can't be ejected

- **Area:** desktop
- **Status:** done
- **Where:** `main`, commits `589900903`, `f86851c8f`, `0ce955c79`
- **Owner:** Vali, agent-assisted

`hdiutil detach` and Finder's eject failed with "a volume is in use", because diskarbitrationd
refused the unmount from diskimagesd. Every `.dmg` stayed mounted until reboot. The same branch adds
`hdiutil` and diskimagesd to the X13s image.

### Web on the full and Secure Boot images

- **Area:** browser
- **Status:** done, opens a window on real hardware
- **Where:** `main`, commit `b5e778ad3`
- **Owner:** Vali, agent-assisted

Only the `wayland` image had a browser, so the `full` image and the Secure Boot image built from it
had none, not even one to download a better browser with. Web and its libraries now go on `full`.
Runs and fetches pages over the network in a VM. In a VM with no GPU, though, it often shows no
window within 3 minutes, on `wayland` as well as `full`, while WebKit renders on the CPU. It opens a window on real hardware. The missing `hicolor`
icon theme only causes a warning, and GTK uses its built-in icons.

### pd-selftest: on-device tests for any machine

- **Area:** release
- **Status:** done, Joe's run on the ThinkPad X13s passed
- **Where:** `main`, commits `817205f7b` to `0d01a8b33`
- **Owner:** Vali, agent-assisted

Runs compat-ci's and appsweep's checks on the machine itself, plus hardware checks (GPU and GL,
network, audio, disks, crashes, failed services), and writes a report in the compat database's
format. Lets testers benchmark real machines, first Joe on the ThinkPad X13s. Works in a VM from a
built `wayland` image, including installing `.dmg` apps, and appsweep from the host still works.
Ships on `full`, `wayland`, `nvidia-580` and `arm64-x13s`. Joe ran it on the ThinkPad X13s and it passed.

### ext4: one busy writer froze the whole system

- **Area:** storage
- **Status:** committed, done
- **Where:** the ext4 kext, `022959898` and `0c23d90e2`
- **Owner:** Vali

On a USB stick, Firefox setting up its profile froze every app, the compositor and the mouse for up
to a second at a time: the mount-wide lock was held across every journal commit. Journal commits
now run on their own thread without that lock, and fsync waits only for its own commit. 2026.12 is
held until this was tested on real hardware, and it was, on the IdeaPad.

**Tried:**

- The commit thread, checked with a userspace crash harness that compiles the real kext code and
  models lost and reordered disk writes: thousands of trials clean, where the old code corrupted up
  to 1 in 8. Kept.
- On the IdeaPad that removed the desktop freezes, but the Dock, the menu bar and Finder still
  waited up to half a second on the same lock. A second pass took `stat`, `fstat`, `readlink` and
  read and write accounting off the lock, batched the zero-fill and moved near-full commits outside
  it. On the IdeaPad, with Firefox writing 14 MB in 20 seconds, no desktop process waited on a file
  call. Kept.

### Intel GL fell back to the CPU on some boots

- **Area:** graphics
- **Status:** committed, done
- **Where:** commits `77a77fc63`, `fec285853`

The compositor tried GL once at start-up. It now retries for a few seconds, and logs which EGL step
failed. GL confirmed on HD 4000 (Ivy Bridge) and UHD 605 (Gemini Lake).

### Fingerprint reader froze the mouse

- **Area:** hardware
- **Status:** committed, done for 2026.12, off by default
- **Where:** commits `4f45a9451`, `1d903b95c`

On a Dell laptop the ControlVault reader never answered, and fingerprintd retried it forever. Each
retry's USB timeouts stalled the mouse. It now gives up after two tries, and fingerprint login is
off by default in 2026.12. See 2027.1.
