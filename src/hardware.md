# Test Hardware

The machines PureDarwin is tested on, and what each one checks. A release candidate is tested on
these before it's signed.

| Machine | CPU and graphics | USB | What it checks |
| --- | --- | --- | --- |
| Dell laptop, Ivy Bridge | HD 4000 (crocus), NVIDIA (nouveau) | Intel 7-series xHCI and EHCI | Intel GL on Gen7, the ControlVault fingerprint reader, EHCI |
| Pentium Silver J5005 | Gemini Lake, UHD 605 (iris) | Intel xHCI | Intel GL on Gen9, multi-interface keyboards on xHCI, the empty menu bar |
| Core 2 Duo | Gen4 if integrated (crocus, i915) | EHCI only | EHCI hot-plug, the CPU floor (no SSE4.1 on early models), the oldest Intel graphics |
| Lenovo ThinkPad X13s | Snapdragon 8cx Gen 3, Adreno 690 | dwc3 | The arm64 laptop image (Joe) |
| NVIDIA test machine | Quadro K620, Tesla V100 (Volta) | | NVIDIA's 580 driver |
| P100 rig, X99 | Tesla P100 (Pascal) | | NVIDIA's 580 driver |
| Intel Galileo Gen 2 | Quark X1000, no GPU | USB 2 | arm64 through a translator, after 2026.12. Shell only, or an MS9133 display |

Keyboard used for USB tests: Razer Huntsman Mini (`1532:0257`), four HID interfaces.
