# Maintenance Releases

Planned for a 2026.12 maintenance release, not tied to a specific one yet. Some may slip to 2027.1.
New bug reports start here, see [Where a new report goes](../statuses.md#where-a-new-report-goes).

### XWayland

- **Area:** desktop
- **Status:** planned
- **Where:** a local worktree, not pushed yet
- **Owner:** Vali

X11 programs on the Wayland desktop. Most of it worked in test builds, and X windows got their title
bars. What's left is putting it on the `full` and `wayland` images and starting it from the session.
Comes after video in Web.

### Keyboards with several USB interfaces type each key twice

- **Area:** USB
- **Status:** planned
- **Where:** tried and reverted: `ce6f02727`, `7f6ce05a7`
- **Owner:** nobody yet

Seen with a Razer keyboard on an Intel xHCI controller. Each interface reports the same key. A
merged key state stopped the doubling but lost releases, leaving keys stuck. The planned fix keeps
each interface's keys apart: a key is down while any interface holds it, up once all have released
it. With it, an unplugged keyboard releases the keys it held, and the compositor stops repeating
when the keyboard goes away.

### The menu bar is empty on a Pentium Silver J5005

- **Area:** desktop
- **Status:** planned
- **Where:** nothing yet
- **Owner:** nobody yet

Gemini Lake, UHD 605. The bar's background draws, but not its logo, menus or clock. Ruled out: the
compositor's GL, missing CPU features, the font cache. Next test: `PD_O2_BACKEND=software` and
`PD_O2_TRACE=1` for the session, to see if app-side GPU drawing on iris is the cause.

### NVIDIA 580 driver on GeForce cards

- **Area:** graphics
- **Status:** planned, waiting for testers
- **Where:** issue #241
- **Owner:** tacogenius (GTX 1070), Vali (V100)

Tested on a Quadro K620 and a Tesla P100. On a GTX 1070 an earlier build fell back to the
framebuffer. Needs a retest on 2026.12, and the V100 for Volta.

### Orange Pi Zero 3 and Zero 4 images

- **Area:** hardware
- **Status:** planned
- **Where:** board support is in the tree
- **Owner:** Vali

The Zero 4 boots to a shell from USB. The Zero 3 isn't tested on hardware yet.

### Page flips spend most of their time in the kernel on Intel

- **Area:** graphics
- **Status:** planned, needs a profile
- **Where:** the i915 framebuffer driver's flip path
- **Owner:** nobody yet

On the same machine the compositor's main thread spent about 65 s in the kernel against 9 s in its
own code, frames sometimes took close to a second, and one present took 11 s. Copying less won't fix
this. Needs a profile of the flip and back-buffer calls on that machine.

### rtw88 (RTL8822CE) does not join, and scanning breaks until a restart

- **Area:** hardware, wireless
- **Status:** planned
- **Where:** PDFBSDrtw88 and wifiutil
- **Owner:** nobody yet

Reported by Dio on an RTL8822CE. wifiutil does not connect to the network, and after that scans come back
broken until the machine restarts. 2026.12.1 lists rtw88 as done, so this is a regression against what
shipped. Likely a scan or association state left stuck after an error, plus a separate join failure in the
association or key handshake. Needed: the network's security type and the kernel log around one failed join
and the first broken scan. Done means joining works on that chip and a failed join leaves scanning working.

### USB Ethernet adapter dropping off the bus

- **Area:** hardware
- **Status:** planned, cause not found
- **Where:** `RavynXHCIPort`, `PDUSBNCM`
- **Owner:** nobody yet

On an IdeaPad with a Realtek RTL8156 adapter, the port reported a status change, then four USB
transaction errors on the bulk-in endpoint, then a disconnect, and the adapter stayed gone until it
was replugged. The status change came first, so the adapter itself reset or dropped. It isn't USB 3
link power management: the driver never enables U1 or U2. In 2026.12 a replug reconnects by itself.

- When a device that was connected disappears and stays gone, power-cycle its port, the electrical
  version of a replug, to bring a wedged device back.
- Detaching the network driver hung teardown for 15 seconds (`IOUSBDevice::terminate ...
  THREAD_TIMED_OUT`). Find what it waits on.
- More logging on that path, to see what the adapter does when it drops.

### Power button does nothing on the IdeaPad

- **Area:** hardware
- **Status:** planned, investigating
- **Where:** PDACPIPlatform (SCI, fixed events, PNP0C0C notify), pdpowerd
- **Owner:** nobody yet

Pressing the power button on the IdeaPad (Ryzen 7520U) does nothing. The path is all there and
set up at boot: uACPI installs the fixed power button handler ("fixed power button no error",
PWRBTN_EN set in PM1 enable 0x4120), finds the PNP0C0C control method button, enables 2 GPEs and
attaches the SCI on GSI 9. pdpowerd is running and waiting. But a press posts no kernel event,
IOPMrootDomain::receivePowerNotification never runs and pdpowerd never wakes (DTrace, 2026-12-12),
so the press dies before the kext's handlers: most likely the SCI never fires.

Next: check whether any SCI arrives at all (plug or unplug the charger, which raises an EC GPE),
the SCI's polarity and trigger (the log shows override flags 0xf, programmed 0x7), the PM1 status
bits after a press, and the EC query path. Battery and sleep work for 2027.1 need the same SCI.

### No audio on the IdeaPad, or any non-Intel HD Audio controller

The speakers, headphones and the internal mic on AMD's analog controller shipped in
[2026.12.1](2026.12.1.md). What follows is the rest.

- **Area:** hardware
- **Status:** speakers, headphones and the internal mic done on `main`, HDMI audio and the coprocessor
  still to do
- **Where:** RavynHDAudio (138dec75a, 6fa82dc10)
- **Owner:** Vali, agent-assisted

The IdeaPad (Ryzen 7520U) had no sound at all. It has two HD Audio controllers, AMD's 1022:15e3
for the analog codec (speakers, headphones, microphone) and the GPU's 1002:1640 for HDMI audio, plus
AMD's audio coprocessor 1022:15e2, which some laptops use for digital microphones. RavynHDAudio
matched only three Intel device IDs.

It now matches 1022:15e3, and picks its outputs from each pin's default configuration instead of
the first output pin: the internal speaker, or line out, and the headphone jack, both fed by the
same converter, with the jack checked twice a second and the output switched when headphones go in
or out. It also skips unsolicited responses, which a codec another OS set up may still send.
Tested on the IdeaPad's Realtek ALC257 with the controller passed through to a virtual machine:
the speaker, the headphones and switching between them by ear. QEMU's emulated Intel codec still
works the same.

Still to do: HDMI audio on 1002:1640, switching to the headset jack's microphone when one is
plugged in, and the coprocessor's digital microphones. Other codecs and Intel laptops haven't been
tested with the new pin selection.

### nouveau on a Quadro 410 (GK107) sometimes falls back to the CPU

- **Area:** graphics
- **Status:** planned
- **Where:** the nouveau port, `PDDRMDevice`
- **Owner:** nobody yet

On a Core 2 Duo with a Quadro 410, boot is slow and one boot stopped at Argon. Another boot logged
a PGRAPH error (-16) from nvc0, and the desktop then drew on the CPU. It doesn't happen every time.
Found during the 2026.12 serial testing. The card is in shit99a now, so it can be retested on the bench.

### X13s: the first wireless join at boot fails

- **Area:** hardware
- **Status:** planned
- **Where:** `org.puredarwin.wifi-autojoin`, `PDQwx`
- **Owner:** nobody yet

On the X13s, pd-selftest 52 seconds after boot found no address and `wifi-autojoin` had exited
with status 1. The wireless network connected later. Find why the first attempt fails, likely the WCN6855
firmware not being ready yet, and wait for it instead of giving up.

### Sluggish window dragging on Intel Gen11 graphics

- **Area:** graphics
- **Status:** planned, cause not found
- **Where:** the i915 driver on Gen11 (Ice Lake), neuswc
- **Owner:** nobody yet

A user on a 10th gen Core i3 with Ice Lake's Gen11 graphics reported the `full` image lagging
badly, with sluggish window dragging. Gen11 should just work with i915. First find out whether the
driver attached and the desktop composites with GL (pd-selftest's `gpu` line says so) or fell back
to drawing on the CPU. If it's on the GPU, profile it alongside the Intel full-screen copy and slow
page flip items above.

### NVIDIA 580 on a Quadro P1000 stops after loading the driver

- **Area:** graphics
- **Status:** planned, cause not found
- **Where:** the `nvidia-580` image, the NVIDIA 580 driver in the auxiliary kernel collection
- **Owner:** nobody yet

On a machine with a Quadro P1000 (GP107, Pascal, `10de:1cb1`) driving the display and an Intel
HD 530 beside it, the 2026.12 `nvidia-580` image's screen froze 0.18 seconds into the kernel log.
The saved log goes on: the console moves to the P1000's firmware framebuffer, the display device
is still busy 2 seconds in, root mounts from USB, launchd starts, and the log ends at 4.4 seconds
while the auxiliary kernel collection with the NVIDIA driver loads. The P1000 is the first Pascal
card with display outputs tried on 580, since the Tesla P100 it was tested on has none, so the
driver's display path on Pascal has not worked yet. Likely the same problem as the GTX 1070 in
[#241](https://github.com/PureDarwin/PureDarwin/issues/241). Next: a serial or netconsole log
past 4.4 seconds, and the driver's own logging turned up.

The `full` image on the same machine loads both GPU drivers. i915 attaches to the HD 530 and
becomes `card0`, and nouveau stops at "attaching the linux driver" on the P1000, the step where
Pascal needs NVIDIA's signed firmware. With nouveau off, Argon starts but the P1000's screen shows
only the cursor, and sometimes the desktop flickers through. The monitor is on the P1000, so the
compositor likely picks `card0`, the Intel GPU with nothing connected. The compositor should pick
the GPU whose connector has a monitor, not the first card. To check: the monitor on the HD 530's
output should give a working desktop through i915.

5d55f9aaa and ff966ed1d, shipped in 2026.12.1, make neuswc open the framebuffer with a monitor behind it
first, which covers the `full` image half of this. Not tried on this machine yet. The 580 display path on
Pascal is untouched.

### The desktop freezes on a Skylake HD 530 when the cursor moves a lot

- **Area:** graphics
- **Status:** planned, cause not found
- **Where:** the i915 driver's cursor plane and page flips, neuswc
- **Owner:** nobody yet

On an i5-6500 (Skylake, HD 530) with the Quadro P1000 taken out, the 2026.12 `full` image reaches
the desktop with GL on i915 (fastfetch: Mesa Intel HD Graphics 530, SKL GT2), but it freezes when
the cursor is moved a lot. Each move updates i915's hardware cursor plane, so heavy motion means a
stream of plane updates, and one that waits on a flip that doesn't finish would stall the
compositor. Likely related to the slow page flips on Intel above. To find out: whether it recovers
after a while or stays frozen, and `dmesg` over ssh while it's frozen for flip timeouts or a GPU
hang.

### One busy app can freeze the whole desktop

- **Area:** desktop
- **Status:** planned, cause not found
- **Where:** neuswc and WindowServer scheduling, the I/O path
- **Owner:** nobody yet

On the same Ryzen 5 4500 with an RX 6600, opening Web froze the whole desktop until a restart. Web draws
on the CPU and loads many small files at once, but a single app should never stop the compositor, the
menu bar or the Dock. Two things to check: that neuswc and WindowServer get scheduling priority over app
threads, and that the burst of file loads isn't hitting a filesystem stall like the ext4 journal commit
under a lock that was fixed before 2026.12. If it happens again: `pd-selftest` before opening Web, and
over ssh while it's frozen `sample neuswc` (or a spindump) and `dmesg | tail -50`.

### GL compositing into the scanout buffers on machines with several GPUs

- **Area:** graphics
- **Status:** planned, worked around in 2026.12.1
- **Where:** neuswc's flip pair (`fb.c`), PD's dma-buf export and import, amdgpu's command submission
- **Owner:** nobody yet

On a Ryzen 9900X with an RX 7800 XT, neuswc imports the display's two scanout buffers into Mesa and renders
into them. On boots where the 7800 XT came up second (it was renderD129, the iGPU renderD128), the first
submission was rejected with EBUSY (-16) and radeonsi aborted, so the desktop flashed and went black. On
boots where it came first, it worked. 2026.12.1 reads GL frames back on any machine with more than one render
node (`ARGON_GFX_FLIP=1` brings the flip pair back to test). Find why the import fails when the display's gpu
isn't the first device, with DTrace on the amdgpu functions returning -EBUSY on such a boot. Also create
neuswc's GL context with reset notification (EGL_EXT_create_context_robustness), so a rejected submission
falls back to the CPU instead of aborting.
