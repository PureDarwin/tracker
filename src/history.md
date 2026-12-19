# History

What each release finished, and what was still being worked on when it went out. Newest release
first. An entry moves here from its release page once it's done.

## 2026.12

Not tagged yet. The ext4 stall fix is tested on real hardware, and the final respin and test run
are next.

### Finished

- **ext4: one writer no longer stalls the whole system.** Journal commits run on their own thread
  without the mount lock, `stat`, `fstat` and `readlink` no longer wait on it at all, and new blocks
  are zeroed in one write per run. On a disk throttled to USB stick speed, the worst `fstat` went
  from 334 ms to under 0.1 ms. Five older journal bugs were fixed along the way. A crash harness
  that models lost and reordered disk writes passes every trial, where the old code failed up to 1
  in 8.
- **Dock:** launching an app no longer waits for the previously launched app to quit, launches no
  longer leak file descriptors, and hovering no longer touches files.
- **Menu bar:** a relaunched app shows its menus again, the bar falls back to Finder's menus when no
  app is in front, and Restart and Shut Down work through loginwindow.
- **Wireless:** joins pick the strongest access point, a disconnect or Forget sticks, Settings no
  longer crashes or hangs during a scan, and the scan list merges instead of clearing.
- **Networking:** a USB Ethernet adapter plugged in after boot gets an address, and `ifconfig` is
  included.
- **Firefox:** no more crashes from text drawn on several threads or from its menus, and the
  "Close Firefox" alert draws its button. Its sandboxed GPU process reaches the real GPU, fonts and
  shared video frames, and the Metal shader compiler builds ANGLE's shader library.
- **Windows:** resizing from a top corner no longer runs off the screen.
- **Alerts:** the old-style alert functions use the modern alert layout.

### Still in progress when it went out

- Fullscreen for Firefox and other apps.
- Clicking a running app in the Dock doesn't bring its window to the front.
- No audio on AMD machines, and Firefox can't decode YouTube's audio through AudioToolbox.
- Resizing from a top corner still flickers for one frame.
- The power button does nothing on the IdeaPad.
