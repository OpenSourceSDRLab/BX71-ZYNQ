# BX71-ZYNQ examples

Folders under `examples/`. All projects use Vivado 2018.3. "Both" means the example exists for XC7Z010 and XC7Z020.

## Verilog tutorial designs (`examples/verilog/`)

| Example | Chip |
|---|---|
| `ch01_bx71_led_flash` | Both |
| `ch02_bx71_led_test` | Both |
| `ch03_bx71_decoder3_8` | Both |
| `ch04_bx71_bin_counter` | Both |
| `ch05_bx71_uart_tx` | Both |
| `ch06_bx71_uart_rx` | Both |
| `ch07_bx71_uart_rx_ctrl_led` | Both |
| `ch08_bx71_fsm_hello` | Both |
| `ch09_bx71_uart_loopback` | Both |
| `ch10_bx71_key_filter` | Both |
| `ch11_bx71_key_led` | Both |
| `ch12_bx71_hex8_hc595` | Both |
| `ch13_bx71_rom_ip` | Both |
| `ch14_bx71_ram_ip_le1` | Both |
| `ch15_bx71_ram_ip` | Both |
| `ch16_bx71_fifo_ip` | Both |
| `ch17_bx71_DDS_AD9767` | Both |
| `ch18_bx71_pll_led` | Both |
| `ch21_bx71_keyboard_4x4` | Both |
| `ch22_bx71_HT6221` | Both |
| `ch23_bx71_DACtlv5618` | Both |
| `ch24_bx71_ADCadc128s102` | Both |
| `ch25_bx71_Dig_Volt` | Both |
| `ch26_bx71_i2c_control` | Both |
| `ch27_bx71_uart_to_eeprom` | Both |
| `ch28_bx71_uart_rtc_tft` | Both |
| `ch29_bx71_VGA_CTRL` | Both |
| `ch31_bx71_tft800x480_ctrl` | Both |
| `ch32_bx71_colour_bar_io_hdmi` | Both |
| `ch33_bx71_rom_image_tft_hdmi800x480` | Both |
| `ch34_bx71_rom_char_tft_hdmi800x480` | Both |
| `ch35_bx71_dync_char_tft_hdmi800x480` | Both |
| `ch37_bx71_fifo_axi4_adapter` | Both |
| `ch38_bx71_uart_hp_ddr3_tft800x480_hdmi` | Both |
| `ch39_bx71_uart_ddr3_tft_hdmi_rgb2gray` | Both |
| `ch40_bx71_uart_ddr3_tft_hdmi_median_filter` | Both |
| `ch41_bx71_uart_ddr3_tft_hdmi_mean_filter` | Both |
| `ch42_bx71_uart_ddr3_tft_hdmi_gaussian_filter` | Both |
| `ch43_bx71_uart_ddr3_tft_hdmi_sobel` | Both |
| `ch45_bx71_ov5640_ddr3_vga` | Both |
| `ch46_bx71_ov5640_ddr3_vga_io_hdmi` | Both |
| `ch47_bx71_ov5640_ddr3_raw2rgb` | Both |
| `ch48_bx71_eth_udp_loopback_rgmii` | Both |
| `ch51_bx71_GMII_RGMII_GMII` | Both |
| `ch52_bx71_arp_send_rgmii` | Both |
| `ch53_bx71_IP_checksum` | Both |
| `ch54_bx71_udp_send_rgmii` | Both |
| `ch55_bx71_udp_send` | Both |
| `ch56_bx71_eth_udp_rx_rgmii` | Both |
| `ch57_bx71_phy_config_mdio` | Both |
| `ch58_bx71_eth_udp_loopback_rgmii` | Both |
| `ch59_bx71_ov5640_udp_rgmii` | Both |
| `ch60_bx71_ov5640x2_udp_rgmii` | Both |
| `ch61_bx71_ad7606_udp_ddr3` | Both |
| `ch62_bx71_eth_udp_rgmii_ddr3_tft` | Both |
| `ch63_bx71_ad1030_udp_ddr3` | Both |
| `ch65_bx71_FX2_SF_Loopback` | Both |
| `ch66_bx71_FX2_Stream_OUT` | Both |
| `ch67_bx71_usb_hp_ddr3_tft_hdmi` | Both |
| `ch68_bx71_FX2_Stream_IN` | Both |
| `ch69_bx71_FX2_Stream_IN_JPEG` | Both |
| `ch70_bx71_fx2_stream_in_ov5640_jpeg` | Both |
| `ch71_bx71_fx2_stream_in_ov5640_rgb` | Both |
| `ch72_bx71_acm7606_ddr3_usb` | Both |
| `extr01_bx71_led_flash_boot` | Both |

## Bare-metal designs (`examples/baremetal/`)

| Example | Chip |
|---|---|
| `ACM7606_Scope` | XC7Z020 (prebuilt only*) |
| `ACM9767_DDS` | XC7Z020 (prebuilt only*) |
| `AD128S_SPI` | Both |
| `ADC128S_Acq_LCD` | XC7Z020 (prebuilt only*) |
| `AXI_DMA` | Both |
| `AXI_GPIO` | Both |
| `AXI_IIC_EEPROM` | Both |
| `AXI_IIC_RTC_Display` | Both |
| `AXI_SPI_Digital_Tube` | Both |
| `AXI_Timer_Intr` | Both |
| `AXI_UartLite_Interrupt` | Both |
| `DDS_SPI` | Both |
| `Digital_Tube_8Bits` | Both |
| `GPIO_Interrupt` | Both |
| `Key_Ctrl_Led` | Both |
| `PS_SPI_Digital_Tube` | Both |
| `PS_UART_Interrupt` | Both |
| `Private_Timer_Tick` | Both |
| `RGB_TFT` | XC7Z020 (prebuilt only*) |
| `RGB_TFT_HDMI` | XC7Z020 (prebuilt only*) |

\* The LCD / HDMI designs `ACM7606_Scope`, `ACM9767_DDS`, `ADC128S_Acq_LCD`, `RGB_TFT`, `RGB_TFT_HDMI` and the Linux HDMI / LCD design use a third-party RGB-to-LCD IP whose source may not be redistributed, so their Vivado sources are not in this repository. Their prebuilt bitstreams are in the release.

## PYNQ designs (`examples/pynq/`)

| Example | Chip |
|---|---|
| `PS_GPIO` | Both |
| `Pynq_Axi_Gpio` | Both |
| `Pynq_Project` | Both |

## Linux HDMI / LCD designs

Prebuilt only* (XC7Z010, XC7Z020): `BX71-ZYNQ_<chip>_linux-hdmi_prebuilt_Vivado2018.3.zip` in the release.

## USB mass storage (`examples/usb-udisk/`)

Available for: XC7Z020

---
<sub>© 2026 OpenSourceSDRLab. All rights reserved.</sub>
