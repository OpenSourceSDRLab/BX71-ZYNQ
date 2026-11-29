module VGA_CTRL_test(
	Clk, 	//50MHZ Clock
	Rst_n,
	VGA_RGB,//TFT Data output
	VGA_HS,	//TFT Horizontal sync signal
	VGA_VS,	//TFT Vertical sync signal
	VGA_BLK,		//VGA Vertical blanking signal
	VGA_CLK		//VGA DAC Output clock
);

	input Clk;
	input Rst_n;
	output [23:0]VGA_RGB;
	output VGA_HS;
	output VGA_VS;
	output VGA_BLK;		//VGA Vertical blanking signal
	output VGA_CLK;		//VGA DAC Output clock
	
	wire [23:0]disp_data;
	wire [9:0]hcount;
	wire [9:0]vcount;
	wire Clk25M;

    parameter DISP_WIDTH  = 640;
    parameter DISP_HEIGHT = 480;
	
    vga_test_pll vga_test_pll
   (
    // Clock out ports
    .clk_out1(Clk25M),     // output clk_out1
    // Status and control signals
    .resetn(Rst_n), // input resetn
    .locked(),       // output locked
   // Clock in ports
    .clk_in1(Clk));      // input clk_in1
	
	VGA_CTRL VGA_CTRL(
		.Clk25M(Clk25M),	//System input clock 25MHZ
		.Rst_n(Rst_n),
		.data_in(disp_data),	//Data to display
		.hcount(hcount),		//VGA Horizontal scan counter
		.vcount(vcount),		//VGA Vertical scan counter
		.VGA_RGB(VGA_RGB),	//VGA Data output
		.VGA_HS(VGA_HS),		//VGA Horizontal sync signal
		.VGA_VS(VGA_VS),		//VGA Vertical sync signal
		.VGA_BLK(VGA_BLK),		//VGA Vertical blanking signal
		.VGA_CLK(VGA_CLK)	//VGA DAC Output clock
	);
	
    colour_bar_dat_gen
    #(
        .DISP_WIDTH(DISP_WIDTH),
        .DISP_HEIGHT(DISP_HEIGHT)
    )colour_bar_dat_gen
    (
        .clk_50M(Clk),
        .reset_n(Rst_n),
        .disp_data_req(1'b1),
        .visible_hcount(hcount),
        .visible_vcount(vcount),
        .disp_data(disp_data)
    );

endmodule
