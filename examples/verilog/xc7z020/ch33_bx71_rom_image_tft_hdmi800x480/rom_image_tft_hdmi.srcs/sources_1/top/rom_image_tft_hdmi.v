/////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2020/07/20 00:00:00
// Design Name: rom_image_tft
// Module Name: rom_image_tft
// Project Name: rom_image_tft
// Target Devices: XC7A35T-2FGG484I
// Tool Versions: Vivado 2018.3
// Description: rom_image_tft_hdmi top level coordinating the PLL, driver, stored data and screen
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module rom_image_tft_hdmi(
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
//Set the image size, the image ROM address width and the background colour
  parameter DISP_IMAGE_W    = 200;
  parameter DISP_IMAGE_H    = 200;
  parameter ROM_ADDR_WIDTH  = 16; //Choose the ROM address width from the depth the image needs
  parameter DISP_BACK_COLOR = 16'hFFFF; //White
//Set the screen size
  parameter TFT_WIDTH  = 800;
  parameter TFT_HEIGHT = 480;
//Image shown in the middle of the screen
  parameter DISP_HBEGIN = (TFT_WIDTH  - DISP_IMAGE_W)/2;
  parameter DISP_VBEGIN = (TFT_HEIGHT - DISP_IMAGE_H)/2;

  wire                      pll_locked;
  wire                      clk_ctrl;
  wire                      tft_reset_n;
  wire [ROM_ADDR_WIDTH-1:0] rom_addra;
	wire [15:0]               disp_data;
	wire [15:0]               rom_data;
    wire                      disp_data_req;
	wire [11:0]               visible_hcount;
	wire [11:0]               visible_vcount;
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
    .clk_out1(loc_clk33M ), // output clk_out1
    .clk_out2(loc_clk165M), // output clk_out2
    // Status and control signals
    .resetn  (reset_n     ), // input reset,active low
    .locked  (pll_locked  ), // output locked
    // Clock in ports
    .clk_in1 (clk50M      )  // input clk_in1
  ); 
    assign led = pll_locked;
  rom_image rom_image (
    .clka  (loc_clk33M  ),   // input wire clka
    .addra (rom_addra ),   // input wire [16 : 0] addra
    .douta (rom_data  )    // output wire [15 : 0] douta
  );  
/*
  //SIM
  assign rom_data = rom_addra;
*/
  image_extract
  #(
    .H_Visible_area (TFT_WIDTH      ), //Display area width
    .V_Visible_area (TFT_HEIGHT     ), //Display area height
    .IMG_WIDTH      (DISP_IMAGE_W   ), //Image width
    .IMG_HEIGHT     (DISP_IMAGE_W   ), //Image height
    .IMG_DATA_WIDTH (16             ), //Image pixel bit width
    .ROM_ADDR_WIDTH (ROM_ADDR_WIDTH )  //Image ROM address width
  )image_extract
  (
    .clk_ctrl       (loc_clk33M     ),
    .reset_n        (pll_locked     ),
    .img_disp_hbegin(DISP_HBEGIN    ),
    .img_disp_vbegin(DISP_VBEGIN    ),
    .disp_back_color(DISP_BACK_COLOR),
    .rom_addra      (rom_addra      ),
    .rom_data       (rom_data       ),
    .Frame_Begin    (Frame_Begin    ),
    .disp_data_req  (disp_data_req  ),
    .visible_hcount (visible_hcount ),
    .visible_vcount (visible_vcount ),
    .disp_data      (disp_data      )
  );
  
	disp_driver disp_driver
	(
		.ClkDisp(loc_clk33M),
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