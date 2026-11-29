---
title: BX71-ZYNQ Quick Start Guide
product: BX71-ZYNQ
doc_id: OSSDRLAB-BX71-ZYNQ-QSG
version: 1.0
date: 2026-11-28
repo: https://github.com/OpenSourceSDRLab/BX71-ZYNQ
---

<!-- ossl:header -->
<p><a href="https://www.opensourcesdrlab.com"><img src="../images/OpenSourceSDRLab-banner.jpg" alt="OpenSourceSDRLab" width="100%"></a></p>

# BX71-ZYNQ Quick Start Guide

| Product | Document | Version | Date |
|---|---|---|---|
| BX71-ZYNQ | OSSDRLAB-BX71-ZYNQ-QSG | 1.0 | 2026-11-28 |
<!-- /ossl:header -->

## 1. Overview

The BX71 is a Zynq-7000 core / development board, available with the XC7Z010 or the XC7Z020 (CLG400). One USB Type-C port supplies power and provides both JTAG and a serial console. This guide shows how to connect the board, run the first designs and rebuild them from source.

## 2. What you need

| Item | Notes |
|---|---|
| BX71 board | check whether it carries an XC7Z010 or an XC7Z020 and use the matching files |
| USB Type-C data cable | power, JTAG and UART |
| PC with Xilinx Vivado and SDK 2018.3 | <https://www.xilinx.com/support/download.html>; during installation also install the cable drivers |
| USB-UART driver | CH9102 / CH343 driver, only if the serial port does not appear automatically |
| Serial terminal | for example MobaXterm or PuTTY |
| Prebuilt files | from the [Releases](../../../releases) page |
| Optional | HDMI monitor, Ethernet cable, microSD card |

## 3. Board connectors and controls

| Item | Function |
|---|---|
| USB Type-C | power, on-board JTAG, USB-UART (PS UART1, MIO48/49) |
| Boot switch (2 positions) | selects JTAG, QSPI or SD-card boot |
| S1 | PS reset |
| S2 / S3 | user keys: PS MIO47 / PL pin T19 (low when pressed) |
| LEDs | PS LED on MIO0, PL LED on pin T10 (high = on) |
| RJ45 | Gigabit Ethernet |
| USB host/device switch and port | USB 2.0; host and device cannot be used at the same time |
| HDMI | display output |
| 40-pin FPC | RGB LCD and touch panel |
| GPIO0, GPIO1 (40-pin) | 36 PL I/O each plus 5 V, 3.3 V and ground |
| Jumper P5 | I/O voltage of the GPIO1 bank: 3.3, 2.5, 1.8 or 1.5 V |

The pin tables are in `hardware/BX71_Pinout.xlsx` and `hardware/BX71_Pinout_Diagram.pdf`.

### Boot switch

The arrows are those printed on the back of the board.

| Mode | Switch 1 | Switch 2 | MIO4 / MIO5 |
|---|---|---|---|
| JTAG | ↑ | ↑ | low / low |
| QSPI | ↑ | ↓ | low / high |
| SD card | ↓ | ↓ | high / high |

> **Tip:** check the P5 jumper before connecting anything to GPIO1.

## 4. First power-up

1. Set the boot switch to **JTAG** and connect the USB Type-C cable to the PC.
2. Open the device manager and check that the JTAG cable and a COM port appear. If the JTAG cable is missing, unplug the board and run `install_digilent.exe` from the cable-driver folder of your Vivado installation.
3. Open Vivado 2018.3, choose **Open Hardware Manager**, then **Open Target > Auto Connect**.

### Run a Verilog example

1. Unzip `BX71-ZYNQ_<chip>_verilog_bitstreams_Vivado2018.3.zip`.
2. In the Hardware Manager right-click the device, choose **Program Device** and select the `.bit` file of `ch01_bx71_led_flash`. Add the `.ltx` file when an example provides one (ILA / VIO).
3. The PL LED blinks.

### Run a bare-metal example

1. Unzip `BX71-ZYNQ_<chip>_baremetal_prebuilt_Vivado2018.3.zip` and open the folder of one example, for example `PS_UART_Interrupt`.
2. Open a serial terminal on the board's COM port at **115200 baud**, 8 data bits, no parity, 1 stop bit.
3. In Xilinx SDK 2018.3 open an XSCT console and run:

        connect
        targets -set -filter {name =~ "ARM*#0"}
        rst -system
        source <path to ps7_init.tcl>
        ps7_init
        ps7_post_config
        targets -set -filter {name =~ "xc7z*"}
        fpga <bitstream>.bit
        targets -set -filter {name =~ "ARM*#0"}
        dow <application>.elf
        con

> **Tip:** `ps7_init.tcl` is inside the `.hdf` file, which is a zip archive.

## 5. Examples and rebuilding from source

| Folder | Contents |
|---|---|
| `examples/verilog/<chip>/` | tutorial designs: LEDs, UART, keys, display, memory IP, DDR3, camera, Ethernet and USB |
| `examples/baremetal/<chip>/` | PS and AXI peripherals: GPIO, timers, interrupts, UART, SPI, I2C, DMA, LCD and HDMI |
| `examples/pynq/<chip>/` | PYNQ overlay designs |

The LCD / HDMI designs `ACM7606_Scope`, `ACM9767_DDS`, `ADC128S_Acq_LCD`, `RGB_TFT`, `RGB_TFT_HDMI` and the Linux HDMI / LCD design use a third-party RGB-to-LCD IP whose source may not be redistributed, so their Vivado sources are not in this repository. Their prebuilt bitstreams are in the release. The full list is in [Examples.md](Examples.md). Several examples need add-on modules (camera, ADC, DAC, expansion board) that are not part of the board.

To rebuild:

1. Open the `.xpr` project in Vivado 2018.3. If Vivado reports locked or out-of-date IP, upgrade the IP and regenerate the output products.
2. Generate the bitstream. For Zynq designs export the hardware including the bitstream and launch SDK.
3. In SDK create a standalone application project, then import the sources of the example's `src` folder and, where present, its `BX71_Lib` folder (or the shared `examples/baremetal/BX71_Lib`).
4. Build and run over JTAG, or create `BOOT.bin` (FSBL, bitstream, application) with **Create Boot Image** for QSPI or SD-card boot.

> **Tip:** use a short path without spaces or non-English characters for the projects.

## 6. Support

- Product page: <https://opensourcesdrlab.com/products/opensourcesdrlab-industrial-grade-zynq7010-7020-fpga-core-board-development-board-jtag-ethernet-bx71>
- Email: support@opensourcesdrlab.com
- Forum: <https://forum.opensourcesdrlab.com>
- Discord: <https://discord.gg/nnxY6DkmvT>

<!-- ossl:footer -->
---
<sub>© 2026 OpenSourceSDRLab. All rights reserved. · <a href="https://www.opensourcesdrlab.com">www.opensourcesdrlab.com</a></sub>
<!-- /ossl:footer -->
