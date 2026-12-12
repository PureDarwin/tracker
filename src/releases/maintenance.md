# Maintenance Releases

Planned for a 2026.12 maintenance release, not tied to a specific one yet. Some may slip to 2027.1.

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

### EHCI interrupt polling can drop keys

- **Area:** USB
- **Status:** planned, unless the 2026.12 hardware test shows it's bad enough to fix now
- **Where:** found while fixing EHCI hot-plug
- **Owner:** nobody yet

Each interrupt read waits under a lock on one shared periodic queue. With many HID interfaces each
is polled only about every 100 ms, and reports that arrive just after a 20 ms timeout are lost. The
real fix is a periodic queue per endpoint that isn't waited on synchronously.

### NVIDIA 580 driver on GeForce cards

- **Area:** graphics
- **Status:** planned, waiting for testers
- **Where:** issue #241
- **Owner:** tacogenius (GTX 1070), Vali (V100)

Tested on a Quadro K620 and a Tesla P100. On a GTX 1070 an earlier build fell back to the
framebuffer. Needs a retest on 2026.12, and the V100 for Volta.
