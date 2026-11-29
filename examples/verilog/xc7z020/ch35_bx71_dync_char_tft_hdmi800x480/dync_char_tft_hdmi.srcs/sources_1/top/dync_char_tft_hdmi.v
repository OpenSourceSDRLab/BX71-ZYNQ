//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2020/07/20 22:48:59
// Design Name: dync_char_tft
// Module Name: dync_char_tft
// Project Name: dync_char_tft
// Target Devices: XC7A35T-2FGG484I
// Tool Versions: Vivado 2018.3
// Description: rom_char_tft_hdmi Top-level file coordinating the PLL, LCD driver and character display
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module dync_char_tft_hdmi(
	clk50M,
	reset_n,

	TFT_rgb,
	TFT_hs,
	TFT_vs,
	TFT_clk,
	TFT_de,
	TFT_pwm,
	//HDMI
	tmds_clk_p, 
    tmds_clk_n, 
    tmds_data_p,
    tmds_data_n, 
	led 	
);

	input         clk50M;   //System clock input, 50M
	input         reset_n;  //Reset input, active low
  
	output [15:0] TFT_rgb;  //TFT Data output
	output        TFT_hs;   //TFT Horizontal sync signal
	output        TFT_vs;   //TFT Vertical sync signal
	output        TFT_clk;  //TFT Pixel clock
	output        TFT_de;   //TFT Data enable
	output        TFT_pwm;  //TFT Backlight control
	
    output        tmds_clk_p;
    output        tmds_clk_n;
    output [2:0]  tmds_data_p;
    output [2:0]  tmds_data_n;
    output        led;
	
//Set the background colour and character colour
	parameter DISP_BACK_COLOR = 16'h001F; //Blue background
	parameter DISP_CHAR_COLOR = 16'h07E0; //Green characters
//Macro for the screen size
	parameter TFT_WIDTH  = 800;
	parameter TFT_HEIGHT = 480;
//Characters shown in the middle of the screen; move them as needed
	parameter DISP_HBEGIN = (TFT_WIDTH  - 160)/2;
	parameter DISP_VBEGIN = (TFT_HEIGHT - 32 )/2;

	wire         pll_locked;
	wire         clk_ctrl;
	wire         sys_reset_n;
	wire [15:0]  tft_disp_data;
	wire         tft_disp_data_req;
	wire [11:0]  visible_hcount;
	wire [11:0]  visible_vcount;
  
	reg          scan_en_pulse;
	wire [39:0]  disp_data_pre;
	reg  [39:0]  disp_data;
	wire [8:0]   extr_data_addr;
	wire [15:0]  extr_data;
	wire [15:0]  update_data;
	wire [9:0]   update_data_wr;
	wire [4:0]   update_data_addr;
	wire [4:0]   ram_addrb;
	wire [159:0] ram_doutb; 
  
	assign sys_reset_n = pll_locked;
	
	wire tft_reset_p;
    wire [4:0]Disp_Red;
    wire [5:0]Disp_Green;
    wire [4:0]Disp_Blue;
    wire [15:0]TFT_rgb;
    wire Frame_Begin;
    wire loc_clk33M;
    wire loc_clk165M;

//-----------------------------------------------------
// debug
//-----------------------------------------------------
  vio_0 vio_0 (
    .clk       (clk_ctrl      ), // input wire clk
    .probe_out0(disp_data_pre )  // output wire [31 : 0] probe_out0
  );
  
  always@(posedge clk_ctrl or negedge sys_reset_n)
  begin
    if(~sys_reset_n)
      disp_data <= 40'd0;
    else
      disp_data <= disp_data_pre;
  end
  
  always@(posedge clk_ctrl or negedge sys_reset_n)
  begin
    if(~sys_reset_n)
      scan_en_pulse <= 1'b0;
    else if(disp_data != disp_data_pre)
      scan_en_pulse <= 1'b1;
    else
      scan_en_pulse <= 1'b0;
  end
//-----------------------------------------------------
  pll pll
  (
    // Clock out ports
    .clk_out1(loc_clk33M  ), // output clk_out1, 33M
	.clk_out2(loc_clk165M ),
    // Status and control signals
    .resetn  (reset_n     ), // input reset,active low
    .locked  (pll_locked  ), // output locked
    // Clock in ports
    .clk_in1 (clk50M      )  // input clk_in1
  );
  
  assign clk_ctrl = loc_clk33M;

  num_lib_rom num_lib_rom (
    .clka  (clk_ctrl       ), // input wire clka
    .addra (extr_data_addr ), // input wire [8 : 0] addra
    .douta (extr_data      )  // output wire [15 : 0] douta
  );

assign update_data = extr_data;

  data_scan_ctrl data_scan_ctrl
  (
    .clk               (clk_ctrl         ),
    .reset_n           (sys_reset_n      ),
    .scan_en_pulse     (scan_en_pulse    ),
    .disp_data         (disp_data        ),//Net name warning: same upper-level instance name as the usual disp_driver data output in other chapters, completely different meaning
    .extr_data_addr    (extr_data_addr   ),
    .update_data_wr    (update_data_wr   ),
    .update_data_addr  (update_data_addr )
  );

genvar i;
generate
  for (i=0; i < 10; i=i+1)
  begin: num_dpram
    num_dpram num_dpram_inst (
      .clka  (clk_ctrl          ), // input wire clka
      .wea   (update_data_wr[i] ), // input wire [0 : 0] wea
      .addra (update_data_addr  ), // input wire [4 : 0] addra
      .dina  (update_data       ), // input wire [15 : 0] dina
      .clkb  (clk_ctrl          ), // input wire clkb
      .addrb (ram_addrb         ), // input wire [4 : 0] addrb
      .doutb (ram_doutb[16*(i+1)-1:16*i] )  // output wire [15 : 0] doutb
    );
  end
endgenerate
  
  char_extract
  #(
    .H_Visible_area   (TFT_WIDTH ), //Display area width
    .V_Visible_area   (TFT_HEIGHT), //Display area height
    .CHAR_WIDTH       (   16     ), //Width of one character
    .CHAR_HEIGHT      (   32     ), //Height of one character
    .ROW_DISP_CHAR_NUM(   10     ), //Characters per line
    .COL_DISP_CHAR_NUM(   1      ), //Number of character lines
    .CHAR_ROM_ADDR_W  (   5      ), //Character ROM address width, log2(CHAR_HEIGHT * COL_DISP_CHAR_NUM)
    .DISP_DATA_W      (   16     )  //Image pixel data width
  )char_extract
  (
    .clk_ctrl        (clk_ctrl         ),
    .reset_n         (sys_reset_n      ),
    .char_disp_hbegin(DISP_HBEGIN      ),
    .char_disp_vbegin(DISP_VBEGIN      ),
    .disp_back_color (DISP_BACK_COLOR  ),
    .disp_char_color (DISP_CHAR_COLOR  ),
    .rom_addra       (ram_addrb        ),
    .rom_data        (ram_doutb        ),
	.Frame_Begin     (Frame_Begin),
    .disp_data_req   (tft_disp_data_req),//Net name warning: same upper-level instance name as the usual disp_driver data output in other chapters, completely different meaning
    .visible_hcount  (visible_hcount   ),
    .visible_vcount  (visible_vcount   ),
    .disp_data       (tft_disp_data    )
  );


	disp_driver disp_driver
	(
		.ClkDisp(clk_ctrl),
		.Rst_p(tft_reset_p),

		.Data(tft_disp_data),//Net name warning: the instance copied from the colour bar and ROM/static character examples uses disp_data, same name as in data_scan_ctrl but a completely different meaning
		.DataReq(tft_disp_data_req),//Net name warning: the instance copied from the colour bar and ROM/static character examples uses disp_data_req, same name as in data_scan_ctrl but a completely different meaning

		.H_Addr(visible_hcount),
		.V_Addr(visible_vcount),
                            
		.Disp_HS(TFT_hs),
		.Disp_VS(TFT_vs),
		.Disp_Red(Disp_Red),
		.Disp_Green(Disp_Green),
		.Disp_Blue(Disp_Blue),
		.Frame_Begin(Frame_Begin),
                            
		.Disp_DE(TFT_de),
		.Disp_PCLK(TFT_clk)
	);

	assign tft_reset_p = ~pll_locked; //Invert the TFT reset provided by the PLL to obtain an active-high reset	
	assign TFT_rgb={Disp_Red,Disp_Green,Disp_Blue};
//	assign TFT_clk=Disp_PCLK;Signal conversion; names and selection follow the declarations of each upper-level file
	assign TFT_pwm=1'b1;

	wire [7:0] disp_blue_8b;
	wire [7:0] disp_green_8b;
	wire [7:0] disp_red_8b;
	assign disp_blue_8b  = {Disp_Blue,Disp_Blue[2:0]};
	assign disp_green_8b = {Disp_Green,Disp_Green[1:0]};
	assign disp_red_8b   = {Disp_Red,Disp_Red[2:0]};
    dvi_encoder u0
    (
        .pixelclk        (loc_clk33M    ),
        .pixelclk5x      (loc_clk165M   ),
        .rst_p           (tft_reset_p   ),
        .blue_din        (disp_blue_8b  ),
        .green_din       (disp_green_8b ),
        .red_din         (disp_red_8b   ),
        .hsync           (TFT_hs        ),
        .vsync           (TFT_vs        ),
        .de              (TFT_de        ),
        .tmds_clk_p      (tmds_clk_p    ),
        .tmds_clk_n      (tmds_clk_n    ),
        .tmds_data_p     (tmds_data_p   ),
        .tmds_data_n     (tmds_data_n   )
    );

endmodule
