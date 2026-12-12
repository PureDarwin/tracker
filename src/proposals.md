# Proposals and Ideas

Ideas that aren't scheduled for any release. Each one says what it would give, what it would cost,
the constraints it has to respect, and the approaches already tried. Taking one on turns it into a
planned entry on a release page.

### A Metal-oriented IR for airjitd

- **Area:** graphics
- **Status:** proposal, long term
- **Where:** src/Tools/airjitd, mslc
- **Owner:** nobody yet

A separate architectural project, much larger than the [OpenGL parity task](releases/later.md) and
not a prerequisite for it. Our own Metal-oriented IR, not LLVM, would hold shader semantics,
resource handling and lowering in one place, with Vulkan, OpenGL and possibly CPU backends lowering
from it. That cuts duplicated work and makes new backends easier.

The constraints:

- No lowest common denominator. The IR must not flatten everything to what both Vulkan and OpenGL
  can do. Each backend keeps access to its native capabilities and optimizations.
- Vulkan is the reference implementation. It must not regress to accommodate OpenGL: same
  correctness and the same speed or better, proven on the Metal test suite and apps before the
  Vulkan path moves onto the IR.

**Tried:** nothing yet.

### Hardware-accelerated desktop on the NVIDIA 580 image

- **Area:** graphics
- **Status:** proposal
- **Where:** neuswc (`libswc/fb.c`, `gpu_renderer`), the NVIDIA userland under elftrans, Venus
- **Owner:** nobody yet

On the NVIDIA 580 image the compositor tries GPU GL on the card five times, fails because Mesa has
no GL driver for an NVIDIA device, then composites on the CPU, about 5 seconds before the first
frame. Checked on the Quadro K620 with the 2026.12 image: the desktop starts every boot, just not
accelerated. A GPU path for the compositor would need GL or Vulkan on top of the NVIDIA userland,
for example through Venus, which already runs as the `venus-vtest` service for Vulkan apps.

**Tried:** nothing yet.

### PureDarwin on the Intel Galileo through a64x

- **Area:** hardware
- **Status:** proposal, in progress
- **Where:** a64x, branch `galileo`
- **Owner:** Vali

Run PureDarwin arm64 on the Galileo Gen 2 (Quark X1000, i586, 256 MB) through a64x's system mode,
the way the TK1 runs it on armv7.

**Tried:**

- User mode: a64x runs arm64 Linux programs on 32-bit x86 from the Quark up, with exact floating
  point on x87 or SSE2 and a Pentium-only JIT, and the Quark's LOCK erratum avoided entirely. Kept,
  but it can't run PureDarwin's own Mach-O programs, so it isn't the route for PD itself.
- System mode with a smaller memory footprint: being worked on. The TK1's 1 GB snapshot doesn't fit
  in 256 MB.

### Clicking the desktop closes open menus

- **Area:** desktop
- **Status:** planned for 2026.12.1, needs a design
- **Where:** MenuBar, WindowServer, neuswc
- **Owner:** nobody yet

Listed here for its tried approaches. The entry itself is on the [2026.12.1](releases/2026.12.1.md)
page.

**Tried:**

- A full-screen catcher window behind the menus. Dropped before 2026.12: the menu closed at once,
  then a haze covered the screen, then the menu ended up below the catcher.
- A popup grab at pop-up menu level. Dropped, see the 2026.12.1 entry.
