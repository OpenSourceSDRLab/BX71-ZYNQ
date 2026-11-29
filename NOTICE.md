# Third-party notices

This repository and its release files contain work by OpenSourceSDRLab together with third-party software. The Apache License 2.0 in [LICENSE](LICENSE) applies **only** to the files created by OpenSourceSDRLab:

- `docs/`, `hardware/`, `images/`, `README.md`
- the Verilog, constraint, C and script sources under `examples/` that carry an OpenSourceSDRLab header or no third-party copyright notice, including `examples/baremetal/BX71_Lib/` except the files listed below.

All other files keep their original copyright notices and licences, which have not been changed:

| Component | Files | Owner | Licence |
|---|---|---|---|
| Xilinx/AMD IP cores, block designs, generated wrappers and driver/example code | `.xci`, `.xcix`, `.bd`, `*_wrapper.v`, files with a Xilinx copyright header, IP templates in `ip_repo/`, and the Xilinx parts of the prebuilt `.bit`, `.hdf` and `.elf` files | Xilinx, Inc. / AMD | Xilinx/AMD licence terms, as stated in each file |
| lwIP TCP/IP stack and lwIP example applications | `examples/pynq/**/LWIP/src/` and the lwIP parts of prebuilt files | Swedish Institute of Computer Science and contributors; Xilinx | BSD-style, as stated in each file header |
| RGB-to-DVI, dynamic clock and display control IP and drivers | `rgb2dvi/` and `axi_dynclk_v1_0/` in `ip_repo/`, `display_ctrl.*`, `dynclk.*`, `lcd_modes.h` | Digilent, Inc. | as stated in each file header |
| CRC-32 generator output | `crc32_d8.v` | Easics NV | permissive notice in the file header |
| I2C EEPROM simulation models | `24LC64.v`, `M24LC04B.v`, `M24LC64.v` (simulation only) | Young Engineering | as stated in each file header |

Not included: the RGB-to-LCD IP used by the LCD / HDMI designs (its source may not be redistributed; it is contained only as object code in the prebuilt LCD / HDMI bitstreams in the release).

Software that is **not** included and must be obtained from its vendor: Xilinx Vivado and SDK 2018.3 (<https://www.xilinx.com/support/download.html>), USB-UART drivers and terminal or image-writing tools.

"Xilinx", "AMD", "Zynq", "Vivado", "Digilent" and other product names are trademarks of their respective owners. They are used here only to describe compatibility and do not imply endorsement.
