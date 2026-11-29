#set UnusedPin
set_property BITSTREAM.CONFIG.UNUSEDPIN Pullnone [current_design]

#switch pin
set_property IOSTANDARD LVCMOS33 [get_ports a]
set_property IOSTANDARD LVCMOS33 [get_ports b]
set_property IOSTANDARD LVCMOS33 [get_ports c]

#out pin
set_property IOSTANDARD LVCMOS33 [get_ports {out[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {out[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {out[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {out[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {out[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {out[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {out[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {out[7]}]



set_property PACKAGE_PIN J14 [get_ports a]
set_property PACKAGE_PIN L14 [get_ports b]
set_property PACKAGE_PIN L15 [get_ports c]


set_property PACKAGE_PIN H20 [get_ports {out[7]}]
set_property PACKAGE_PIN J20 [get_ports {out[6]}]
set_property PACKAGE_PIN H18 [get_ports {out[5]}]
set_property PACKAGE_PIN J18 [get_ports {out[4]}]
set_property PACKAGE_PIN E18 [get_ports {out[3]}]
set_property PACKAGE_PIN D20 [get_ports {out[2]}]
set_property PACKAGE_PIN D19 [get_ports {out[1]}]
set_property PACKAGE_PIN B20 [get_ports {out[0]}]
