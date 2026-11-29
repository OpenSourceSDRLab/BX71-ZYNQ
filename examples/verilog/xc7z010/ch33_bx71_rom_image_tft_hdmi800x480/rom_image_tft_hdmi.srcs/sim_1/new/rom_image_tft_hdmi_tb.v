/////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2020/07/20 00:00:00
// Design Name: rom_image_tft
// Module Name: rom_image_tft_tb
// Project Name: rom_image_tft
// Target Devices: XC7A35T-2FGG484I
// Tool Versions: Vivado 2018.3
// Description: rom_image_tft Testbench
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
`timescale 1ns/1ns
`define CLK_PERIOD 20

module rom_image_tft_hdmi_tb();

	reg        clk50M;	       //Module global clock input, 50M
	reg        reset_n;        //Reset input, active low

	wire[15:0] TFT_rgb;        //TFT Data output
	wire       TFT_hs;         //TFT Horizontal sync signal
	wire       TFT_vs;         //TFT Vertical sync signal
	wire       TFT_clk;        //TFT Pixel clock
	wire       TFT_de;         //TFT Data enable
	wire       TFT_pwm;        //TFT Backlight control

	initial clk50M = 1;
	always#(`CLK_PERIOD/2) clk50M = ~clk50M;

    rom_image_tft_hdmi u1(
        .clk50M(clk50M),
        .reset_n(reset_n),
        .TFT_rgb(TFT_rgb),
        .TFT_hs(TFT_hs),
        .TFT_vs(TFT_vs),
        .TFT_clk(TFT_clk),
        .TFT_de(TFT_de),
        .TFT_pwm(TFT_pwm),     
	    .tmds_clk_p(), 
        .tmds_clk_n(), 
        .tmds_data_p(),
        .tmds_data_n(), 
	    .led()     
    );

	initial begin
		reset_n = 0;
		#(`CLK_PERIOD *20 +1);
		reset_n = 1;
    
    @(posedge u1.disp_driver.Frame_Begin);
    @(posedge u1.disp_driver.Frame_Begin);
    #200;
    $stop;
	end

endmodule
