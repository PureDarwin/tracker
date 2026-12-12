# History

What each release finished, and what was still being worked on when it went out. Newest release
first. An entry moves here from its release page once it's done.

## 2026.12

Not tagged yet. The release is held until the ext4 stall fix is tested on real hardware.

### Finished

- **ext4: one writer no longer stalls the whole system.** Journal commits run on their own thread
  without the mount lock, and four older journal ordering bugs were fixed with them. A crash harness
  that models lost and reordered disk writes passes thousands of trials, where the old code failed
  up to 1 in 8.
- **Dock:** launching an app no longer waits for the previously launched app to quit, launches no
  longer leak file descriptors, and hovering no longer touches files.
- **Menu bar:** a relaunched app shows its menus again, the bar falls back to Finder's menus when no
  app is in front, and Restart and Shut Down work through loginwindow.
- **Wi-Fi:** joins pick the strongest access point, a disconnect or Forget sticks, Settings no
  longer crashes or hangs during a scan, and the scan list merges instead of clearing.
- **Networking:** a USB Ethernet adapter plugged in after boot gets an address, and `ifconfig` is
  included.
- **Firefox:** no more crashes from text drawn on several threads or from its menus, and the
  "Close Firefox" alert draws its button.
- **Windows:** resizing from a top corner no longer runs off the screen.
- **Alerts:** the old-style alert functions use the modern alert layout.

### Still in progress when it went out

- Firefox's GPU process falls back to software rendering inside its sandbox, and prints fontconfig
  errors. Being fixed.
- Resizing from a top corner still flickers for one frame.
- The power button does nothing on the IdeaPad.
