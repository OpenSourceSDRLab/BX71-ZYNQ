<p><a href="https://www.opensourcesdrlab.com"><img src="images/OpenSourceSDRLab-banner.jpg" alt="OpenSourceSDRLab" width="100%"></a></p>

# BX71-ZYNQ

Schematics, pin assignment, example designs and prebuilt files for the **OpenSourceSDRLab BX71**, an industrial-grade Zynq-7000 (XC7Z010 or XC7Z020) core / development board with on-board JTAG, Gigabit Ethernet, USB, HDMI and two 40-pin I/O headers.

<p align="center">
  <img src="images/BX71-main.jpg" alt="BX71" width="45%">
  <img src="images/BX71-angle.jpg" alt="BX71, angled view with accessories" width="45%">
</p>

## Product link

<https://opensourcesdrlab.com/products/opensourcesdrlab-industrial-grade-zynq7010-7020-fpga-core-board-development-board-jtag-ethernet-bx71>

## About the board

- SoC: Xilinx/AMD Zynq-7000 **XC7Z010** or **XC7Z020** (CLG400), two versions of the same board
- Memory: 512 MB DDR3L (MT41K256M16, 16-bit), 16 MB quad-SPI flash (W25Q128JV), microSD slot
- Debug: one USB Type-C port for power, on-board JTAG (JTAG18M02HS2) and USB-UART (CH9102F, PS UART1)
- Network and USB: Gigabit Ethernet (RGMII, RTL8211F or YT8531H depending on revision), USB 2.0 (USB3320, host/device switch)
- Display: HDMI output and a 40-pin RGB LCD / touch connector (the product page lists the LCD connector for the 7020 version)
- Expansion: two 40-pin headers with 36 PL I/O each; the I/O voltage of the GPIO1 bank is jumper selectable (3.3 / 2.5 / 1.8 / 1.5 V)
- Clocks: 50 MHz (PL, pin U18) and 33.333 MHz (PS)
- Boot: JTAG, QSPI or SD card, selected with a DIP switch
- Tool version of all examples: Vivado / SDK **2018.3**

## Quick start

1. Connect the USB Type-C port to your PC and set the boot switch to **JTAG**.
2. Download the bitstream package for your chip from the [Releases](../../releases) page.
3. Program `ch01_bx71_led_flash` with the Vivado 2018.3 Hardware Manager; the PL LED blinks.

The full steps, including the bare-metal examples and rebuilding from source, are in the **[Quick Start Guide](docs/Quick-Start-Guide.md)** ([PDF](docs/Quick-Start-Guide.pdf)).

## Repository layout

| Path | Contents |
|---|---|
| `hardware/` | Schematics (revisions V4 and V3), assembly drawings, pinout diagram and pin tables |
| `examples/verilog/` | Verilog tutorial designs, by chapter, for XC7Z010 and XC7Z020 |
| `examples/baremetal/` | Zynq bare-metal designs (hardware project and C application) and the shared `BX71_Lib` |
| `examples/pynq/` | PYNQ example designs |
| `examples/usb-udisk/` | USB mass-storage example (XC7Z020) |
| `docs/` | Quick Start Guide (Markdown and PDF) and the [list of examples](docs/Examples.md) |
| `images/` | Product photos |

## Downloads (Releases)

Prebuilt files are attached to the [Releases](../../releases) page (replace `<chip>` with `xc7z010` or `xc7z020`):

| File | Contents |
|---|---|
| `BX71-ZYNQ_<chip>_verilog_bitstreams_Vivado2018.3.zip` | Bitstreams of the Verilog tutorial designs |
| `BX71-ZYNQ_<chip>_baremetal_prebuilt_Vivado2018.3.zip` | Bitstream, `.hdf` and application `.elf` per bare-metal example |
| `BX71-ZYNQ_<chip>_linux-hdmi_prebuilt_Vivado2018.3.zip` | Bitstream and `.hdf` of the Linux HDMI / LCD design (prebuilt only, see note below) |
| `BX71-ZYNQ_<chip>_pynq_overlays_Vivado2018.3.zip` | PYNQ overlays |
| `SHA256SUMS.txt` | SHA-256 checksums |

The LCD / HDMI designs `ACM7606_Scope`, `ACM9767_DDS`, `ADC128S_Acq_LCD`, `RGB_TFT`, `RGB_TFT_HDMI` and the Linux HDMI / LCD design use a third-party RGB-to-LCD IP whose source may not be redistributed, so their Vivado sources are not in this repository. Their prebuilt bitstreams are in the release.

Check a download with `shasum -a 256 -c SHA256SUMS.txt` (macOS / Linux) or `certutil -hashfile <file> SHA256` (Windows).

## Licence

Files created by OpenSourceSDRLab are released under the [Apache License 2.0](LICENSE). Parts of the examples come from Xilinx/AMD, Digilent, the lwIP project and other third parties and remain under their own licences; see [NOTICE.md](NOTICE.md).

## Support

- Email: support@opensourcesdrlab.com
- Forum: <https://forum.opensourcesdrlab.com>
- Discord: <https://discord.gg/nnxY6DkmvT>
- Blog and user manuals: <https://blog.opensourcesdrlab.com>

---
<sub>© 2026 OpenSourceSDRLab. All rights reserved. · <a href="https://www.opensourcesdrlab.com">www.opensourcesdrlab.com</a></sub>
