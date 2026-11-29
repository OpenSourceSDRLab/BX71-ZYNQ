set_property SEVERITY {Warning} [get_drc_checks NSTD-1]
set_property SEVERITY {Warning} [get_drc_checks RTSTAT-1]
set_property SEVERITY {Warning} [get_drc_checks UCIO-1]

set_property IOSTANDARD LVCMOS33 [get_ports ADC128S_io0_io]
set_property IOSTANDARD LVCMOS33 [get_ports ADC128S_io1_io]
set_property IOSTANDARD LVCMOS33 [get_ports ADC128S_sck_io]
set_property IOSTANDARD LVCMOS33 [get_ports ADC128S_ss1_o]
set_property IOSTANDARD LVCMOS33 [get_ports ADC128S_ss2_o]
set_property IOSTANDARD LVCMOS33 [get_ports ADC128S_ss_io]
set_property PACKAGE_PIN L17 [get_ports ADC128S_io0_io]
set_property PACKAGE_PIN L16 [get_ports ADC128S_io1_io]
set_property PACKAGE_PIN K18 [get_ports ADC128S_sck_io]
set_property PACKAGE_PIN L19 [get_ports ADC128S_ss_io]

set_property IOSTANDARD LVCMOS33 [get_ports DIG_TUB_io0_io]
set_property IOSTANDARD LVCMOS33 [get_ports DIG_TUB_io1_io]
set_property IOSTANDARD LVCMOS33 [get_ports DIG_TUB_sck_io]
set_property IOSTANDARD LVCMOS33 [get_ports DIG_TUB_ss1_o]
set_property IOSTANDARD LVCMOS33 [get_ports DIG_TUB_ss2_o]
set_property IOSTANDARD LVCMOS33 [get_ports DIG_TUB_ss_io]
set_property PACKAGE_PIN A20 [get_ports DIG_TUB_ss_io]
set_property PACKAGE_PIN B19 [get_ports DIG_TUB_io0_io]

set_property IOSTANDARD LVCMOS33 [get_ports {KEY_tri_io[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {KEY_tri_io[0]}]
set_property PACKAGE_PIN E19 [get_ports {KEY_tri_io[0]}]
set_property PACKAGE_PIN F19 [get_ports {KEY_tri_io[1]}]

set_property PACKAGE_PIN C20 [get_ports DIG_TUB_sck_io]


