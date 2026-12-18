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
- **Status:** proposal, merged
- **Where:** neuswc (`libswc/fb.c`, `gpu_renderer`), the NVIDIA userland under elftrans, Venus
- **Owner:** nobody yet

On the NVIDIA 580 image the compositor tries GPU GL on the card five times, fails because Mesa has
no GL driver for an NVIDIA device, then composites on the CPU, about 5 seconds before the first
frame. Checked on the Quadro K620 with the 2026.12 image: the desktop starts every boot, just not
accelerated. A GPU path for the compositor would need GL or Vulkan on top of the NVIDIA userland,
for example through Venus, which already runs as the `venus-vtest` service for Vulkan apps.

Two paths are on `main`, neither checked on the K620 yet: neuswc compositing with zink over `venus-vtest`
(0b0c5d311), and `pdnvgl`, a daemon that runs the NVIDIA userland's own EGL and GL for neuswc (0bcf8c4fd).

**Tried:** nothing on hardware yet.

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

### riscv64 back on real hardware

- **Area:** hardware
- **Status:** proposal
- **Where:** the riscv64 port (xnu, PDRiscvPlatformExpert, the riscv64 Mach-O toolchain and userland)
- **Owner:** Vali

The riscv64 port is substantial: the kernel, a platform expert, a Mach-O toolchain and userland up
to Foundation and launchd, booting QEMU's `virt` board. Argon was planned but never happened, as
arm64 and x86 took priority. Any board it targets has to be cheap and easy to get, and most riscv64
boards stopped being either when memory prices shot up: with memory that expensive, makers built for
arm64, the established platform with the larger market, and experimental hardware like riscv64 lost
out. Two families still qualify:

- **Sophgo SG2002 and SG2000** (T-Head C906): the most common riscv64 chips, on boards like the
  Pine64 Oz64. Low RAM, T-Head's own page table memory attributes, and a pre-1.0 vector extension.
  An SG2002 can also boot its Cortex-A53 instead, which gives an arm64 reference on the same board.
  These chips have no display output to speak of. A board with a USB host port, like the Milk-V
  Duo S, could drive a screen through an MS9133 USB display adapter, which PureDarwin already has a
  driver for. That needs the board's USB host controller working first.
- **StarFive JH7110** (SiFive U74): the VisionFive 2, Orange Pi RV, Milk-V Mars and STAR64 all use
  it, so one port covers whichever is in stock. Standard memory types, Imagination BXE GPU.

The order:

1. Check the port still builds. If it does, see whether it boots in QEMU, and if not, estimate how
   long it would take to get there.
2. The SG2002 is the first hardware port, since one is already on the bench.
3. QEMU's `virt` board stays as the baseline: once Argon runs there, it's the reference to compare
   real boards against.
4. A JH7110 board, the Orange Pi RV 2GB at about 53 USD delivered, is only worth buying if the build
   goes smoothly.

**Tried:**

- The build check, December 2026. The toolchain, compiler-rt and the kernel still built. Everything
  else failed only on things added after the port was last tested in September, all fixed in
  `63deab233`, `0abd244eb` and `d1a41552c`: corecrypto had no riscv64 entry in its architecture
  tables, the riscv64 libSystem build didn't supply five exports added since, `ldid` aborts on
  riscv64 binaries when signing, CoreFoundation linked an x86_64 stub of Foundation, and the riscv64
  userland target list was missing eight tools. The whole image now builds.
- Booting it in QEMU. The kernel boots, mounts the ext4 root and starts launchd, which then dies of
  a stack overflow (SIGSEGV) before printing its startup banner, so the kernel panics. A
  bring-up kernel that prints PID 1's registers when it dies showed the fault in libSystem's `stat`,
  calling itself. A legacy x86_64 `stat` with 32-bit inode numbers, added on December 9, is
  exported as `_stat` and calls the real `stat`. On x86_64 the real one has another name, but on
  riscv64 it is `_stat` too, so the wrapper replaced it and recursed. With the wrapper built only
  on x86_64 (`e8827343e`), riscv64 boots to a root shell in QEMU again, as it did in September.
- Under a debugger, the kernel once panicked in early boot on `prng_random.c:334`, the random
  number setup running off the boot CPU. Three normal boots with two CPUs all reached the shell,
  with the PRNG set up before the second CPU starts, as the code requires. It only showed up under
  the debugger, so riscv64 runs with two CPUs as before.

### lspci and ip for people coming from Linux

- **Area:** userland
- **Status:** proposal
- **Where:** src/Userspace, new lspci and ip tools
- **Owner:** nobody yet

Bug reports and help threads keep asking people for `lspci -nn` and `ip addr`, and anyone coming from
Linux reaches for them first. PD has the same information, but only through `ioreg` and `ifconfig`,
so every request needs translating. Two small tools would close that gap:

- `lspci` walks the IORegistry's PCI devices and prints the Linux layout, `bus:dev.fn class: vendor
  device [vvvv:dddd] (rev nn)`, with `-nn`, `-v` (BARs, IRQ, the matched driver) and `-k` (the kext
  bound to each device). Names come from a pci.ids database, which is BSD-3 or GPL-2 dual licensed,
  so it ships under BSD-3.
- `ip` covers `ip addr`, `ip link` and `ip route` over the same calls `ifconfig` and `route` use,
  read-only at first. Changing settings stays with `ifconfig`, `route` and Settings.

Both are PD's own code, BSD licensed, written fresh. Linux's pciutils and iproute2 are GPL and stay
off-limits. The macOS tools stay the primary interface: these are translations, not replacements.
Done means the two commands give output a Linux user can read without help, on x86_64 and arm64.

**Tried:** nothing yet.

### kexec for XNU on x86

- **Area:** kernel
- **Status:** proposal
- **Where:** xnu (osfmk/i386, a new loader syscall or IOKit user client), xnu-loader's boot_args handoff
- **Owner:** nobody yet

Load a new kernel and kernel collections from the running system and jump into them without going
through the firmware. Testing a kernel on hardware today means writing about 38 MB to a small,
slow EFI system partition and waiting for a full firmware reboot every time. kexec would load
them from the root disk and boot straight into them.

The pieces:

- A loader in the running kernel that reads the kernel collection and the aux KC into physically
  contiguous memory, with boot args, the memory map and the framebuffer info.
- A handoff that rebuilds what xnu-loader passes today: the boot_args struct with the EFI memory
  map, the device tree and video info, mostly copied from what the current boot received.
- A shutdown path that quiesces devices so DMA stops, parks all CPUs but one, turns paging off and
  jumps to the new kernel's entry point.

The constraints:

- EFI boot services are gone by then, so the new kernel must not need them, and the framebuffer it
  starts on is the one the DRM driver left running (the panic console already tracks that buffer).
- Devices still doing DMA into the new kernel's memory are the main risk. A first version can
  require the GPU, network and storage drivers that can't be quiesced to be unloaded first.

**Tried:** nothing yet.

### Installing themes and add-ons properly

- **Area:** desktop, packaging
- **Status:** proposal
- **Where:** Installer/pkg tooling, Settings, NSInterfaceTheme
- **Owner:** nobody yet

The PureDarwin Xmas theme for 2026-12-26 ships as one archive with `install.sh` and `uninstall.sh`.
That is fine for a one-off, but every theme or add-on would repeat the same script work. The proper
way: themes and small add-ons (applets, LaunchAgents) ship as signed packages that Installer opens
with a double-click, recorded in the package receipts so they can be removed cleanly. Settings
gets an Appearance pane that lists installed themes, switches between them live and removes them.
Signing uses the same pdkey release keys as images.

Done means a theme goes from download to active without Terminal, and comes off again leaving
nothing behind, on x86_64 and arm64.

**Tried:** the Xmas theme's archive plus install script, the stopgap this replaces.
