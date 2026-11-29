/////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2020/07/20 00:00:00
// Design Name: rom_char_tft
// Module Name: rom_char_tft
// Project Name: rom_char_tft
// Target Devices: XC7A35T-2FGG484I
// Tool Versions: Vivado 2018.3
// Description: rom_char_tft Top-level file coordinating the PLL, LCD driver and character display
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module rom_char_tft_hdmi(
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
	
	//Set the character size and the character ROM address width
	parameter CHAR_WIDTH        = 16; //Width of one character
	parameter CHAR_HEIGHT       = 32; //Height of one character
	parameter ROW_DISP_CHAR_NUM = 14; //Characters per line
	parameter COL_DISP_CHAR_NUM = 2 ; //Number of character lines
	parameter CHAR_ROM_ADDR_W   = 6 ; //Character ROM address width, log2(CHAR_HEIGHT * COL_DISP_CHAR_NUM)
	parameter DISP_BACK_COLOR = 16'hFFFF; //White background
	parameter DISP_CHAR_COLOR = 16'h0000; //Black characters
	//Set the TFT screen size
	parameter TFT_WIDTH  = 800;
	parameter TFT_HEIGHT = 480;
	//Total pixel width and height of the displayed string
	localparam DISP_CHAR_TOTAL_W = CHAR_WIDTH  * ROW_DISP_CHAR_NUM;
	localparam DISP_CHAR_TOTAL_H = CHAR_HEIGHT * COL_DISP_CHAR_NUM;
	//Characters shown in the middle of the screen
	localparam DISP_HBEGIN = (TFT_WIDTH  - DISP_CHAR_TOTAL_W)/2;
	localparam DISP_VBEGIN = (TFT_HEIGHT - DISP_CHAR_TOTAL_H)/2;

	wire                         pll_locked;
	wire                         clk_ctrl;
	wire                         tft_reset_n;
	wire [15:0]                  disp_data;
	wire                         disp_data_req;
	wire [11:0]                  visible_hcount;
	wire [11:0]                  visible_vcount;

	wire [CHAR_ROM_ADDR_W-1:0]   rom_addra;
	wire [DISP_CHAR_TOTAL_W-1:0] rom_data;
  
	assign tft_reset_n = pll_locked;
	wire tft_reset_p;
    wire [4:0]Disp_Red;
    wire [5:0]Disp_Green;
    wire [4:0]Disp_Blue;
    wire [15:0]TFT_rgb;
    wire Frame_Begin;
    wire loc_clk33M;
    wire loc_clk165M;
    
  pll pll
  (
    // Clock out ports
    .clk_out1(loc_clk33M   ), // output clk_out1
    .clk_out2(loc_clk165M   ), // output clk_out2
    // Status and control signals
    .resetn  (reset_n    ), // input reset,active low
    .locked  (pll_locked ), // output locked
    // Clock in ports
    .clk_in1 (clk50M     )  // input clk_in1
  );
  
  assign clk_ctrl = loc_clk33M;
  
  char_rom char_rom (
    .clka  (clk_ctrl  ),   // input wire clka
    .addra (rom_addra ),   // input wire [16 : 0] addra
    .douta (rom_data  )    // output wire [15 : 0] douta
  );

  char_extract
  #(
    .H_Visible_area   (TFT_WIDTH        ), //Display area width
    .V_Visible_area   (TFT_HEIGHT       ), //Display area height
    .CHAR_WIDTH       (CHAR_WIDTH       ), //Width of one character
    .CHAR_HEIGHT      (CHAR_HEIGHT      ), //Height of one character
    .ROW_DISP_CHAR_NUM(ROW_DISP_CHAR_NUM), //Characters per line
    .COL_DISP_CHAR_NUM(COL_DISP_CHAR_NUM), //Number of character lines
    .CHAR_ROM_ADDR_W  (CHAR_ROM_ADDR_W  ), //Character ROM address width, log2(CHAR_HEIGHT * COL_DISP_CHAR_NUM)
    .DISP_DATA_W      (     16          )  //Image pixel data width
  )char_extract
  (
    .clk_ctrl        (clk_ctrl       ),
    .reset_n         (tft_reset_n    ),
    .char_disp_hbegin(DISP_HBEGIN    ),
    .char_disp_vbegin(DISP_VBEGIN    ),
    .disp_back_color (DISP_BACK_COLOR),
    .disp_char_color (DISP_CHAR_COLOR),
    .rom_addra       (rom_addra      ),
    .rom_data        (rom_data       ),
    .Frame_Begin     (Frame_Begin    ),
    .disp_data_req   (disp_data_req  ),
    .visible_hcount  (visible_hcount ),
    .visible_vcount  (visible_vcount ),
    .disp_data       (disp_data      )
  );

	disp_driver disp_driver
	(
		.ClkDisp(clk_ctrl),
		.Rst_p(tft_reset_p),

		.Data(disp_data),
		.DataReq(disp_data_req),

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