create_clock -period 40.000 -waveform {0.000 20.000} [get_ports cmos1_pclk]
create_clock -period 40.000 -waveform {0.000 20.000} [get_ports cmos2_pclk]

set_clock_groups -asynchronous -group [get_clocks [get_clocks -of_objects [get_pins pll/inst/plle2_adv_inst/CLKOUT0]]] -group [get_clocks [get_clocks -of_objects [get_pins pll/inst/plle2_adv_inst/CLKOUT1]]]
set_false_path -from [get_pins image_mingle_inst/correct_set_pro.image1_buffer/U0/inst_fifo_gen/gconvfifo.rf/grf.rf/rstblk/ngwrdrst.grst.g7serrst.gsckt_wrst.gic_rst.wr_rst_busy_i_reg/C] -to [get_pins {image_mingle_inst/correct_set_pro.curr_state_reg[1]/D}]
set_false_path -from [get_pins image_mingle_inst/correct_set_pro.image1_buffer/U0/inst_fifo_gen/gconvfifo.rf/grf.rf/rstblk/ngwrdrst.grst.g7serrst.gsckt_wrst.gic_rst.wr_rst_busy_i_reg/C] -to [get_pins {image_mingle_inst/correct_set_pro.curr_state_reg[0]/D}]
set_false_path -from [get_pins image_mingle_inst/correct_set_pro.image2_buffer/U0/inst_fifo_gen/gconvfifo.rf/grf.rf/rstblk/ngwrdrst.grst.g7serrst.gsckt_wrst.gic_rst.wr_rst_busy_i_reg/C] -to [get_pins {image_mingle_inst/correct_set_pro.curr_state_reg[1]/D}]
set_false_path -from [get_pins image_mingle_inst/correct_set_pro.image2_buffer/U0/inst_fifo_gen/gconvfifo.rf/grf.rf/rstblk/ngwrdrst.grst.g7serrst.gsckt_wrst.gic_rst.wr_rst_busy_i_reg/C] -to [get_pins {image_mingle_inst/correct_set_pro.curr_state_reg[0]/D}]
