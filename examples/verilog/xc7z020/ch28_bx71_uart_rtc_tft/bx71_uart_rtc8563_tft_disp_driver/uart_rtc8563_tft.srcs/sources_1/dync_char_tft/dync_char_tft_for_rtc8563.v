/////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2020/07/20 00:00:00
// Design Name: dync_char_tft
// Module Name: dync_char_tft
// Project Name: dync_char_tft
// Target Devices: XC7A35T-2FGG484I
// Tool Versions: Vivado 2018.3
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module dync_char_tft_for_rtc8563
#(
  parameter TFT_WIDTH  = 800,
  parameter TFT_HEIGHT = 480 
)
(
  clk,
  reset_n,
  tft_ctrl_clk,

  char_disp_hbegin,
  char_disp_vbegin,
  disp_back_color,
  disp_char_color,  
  scan_en_pulse,
  disp_data,

	TFT_rgb,
	TFT_hs,
	TFT_vs,
	TFT_clk,
	TFT_de,
	TFT_pwm
);
  input         clk;         //Module working clock input
	input         reset_n;     //Reset input, active low
  input         tft_ctrl_clk;//TFT Screen control clock

  input  [15:0] char_disp_hbegin; //Column coordinate on the TFT of the image top-left pixel
  input  [15:0] char_disp_vbegin; //Row coordinate on the TFT of the image top-left pixel
  input  [15:0] disp_back_color;  //Background colour
  input  [15:0] disp_char_color;  //Character colour  
  input         scan_en_pulse;
  input  [39:0] disp_data; 
  
	output [15:0] TFT_rgb;  //TFT Data output
	output        TFT_hs;   //TFT Horizontal sync signal
	output        TFT_vs;   //TFT Vertical sync signal
	output        TFT_clk;  //TFT Pixel clock
	output        TFT_de;   //TFT Data enable
	output        TFT_pwm;  //TFT Backlight control

	wire [15:0]  tft_disp_data;
  wire         tft_disp_data_req;
	wire [11:0]  visible_hcount;
	wire [11:0]  visible_vcount;
  wire         Frame_Begin;
  
  wire [8:0]   extr_data_addr;
  wire [15:0]  extr_data;
  wire [15:0]  update_data;
  wire [9:0]   update_data_wr;
  wire [4:0]   update_data_addr;
  wire [4:0]   ram_addrb;
  wire [159:0] ram_doutb;

//	assign sys_reset_n = pll_locked;
	
	wire tft_reset_p;
    wire [4:0]Disp_Red;
    wire [5:0]Disp_Green;
    wire [4:0]Disp_Blue;
    wire [15:0]TFT_rgb;
    wire Frame_Begin;  

  num_lib_rom num_lib_rom (
    .clka  (clk            ), // input wire clka
    .addra (extr_data_addr ), // input wire [8 : 0] addra
    .douta (extr_data      )  // output wire [15 : 0] douta
  );

assign update_data = extr_data;

  data_scan_ctrl data_scan_ctrl
  (
    .clk               (clk              ),
    .reset_n           (reset_n          ),
    .scan_en_pulse     (scan_en_pulse    ),
    .disp_data         (disp_data        ),
    .extr_data_addr    (extr_data_addr   ),
    .update_data_wr    (update_data_wr   ),
    .update_data_addr  (update_data_addr )
  );

genvar i;
generate
  for (i=0; i < 10; i=i+1)
  begin: num_dpram
    num_dpram num_dpram_inst (
      .clka  (clk               ), // input wire clka
      .wea   (update_data_wr[i] ), // input wire [0 : 0] wea
      .addra (update_data_addr  ), // input wire [4 : 0] addra
      .dina  (update_data       ), // input wire [15 : 0] dina
      .clkb  (tft_ctrl_clk      ), // input wire clkb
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
    .clk_ctrl        (tft_ctrl_clk     ),
    .reset_n         (reset_n          ),
    .char_disp_hbegin(char_disp_hbegin ),
    .char_disp_vbegin(char_disp_vbegin ),
    .disp_back_color (disp_back_color  ),
    .disp_char_color (disp_char_color  ),
    .rom_addra       (ram_addrb        ),
    .rom_data        (ram_doutb        ),
    .Frame_Begin     (Frame_Begin      ),
    .disp_data_req   (tft_disp_data_req),
    .visible_hcount  (visible_hcount   ),
    .visible_vcount  (visible_vcount   ),
    .disp_data       (tft_disp_data    )
  );

	disp_driver disp_driver
	(
		.ClkDisp(tft_ctrl_clk),    //Note whether tft_ctrl_clk or clk_ctrl is used: in the instantiation (upper-level name in brackets) the clock name differs from earlier chapters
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

//	assign tft_reset_p = ~pll_locked; //Invert the TFT reset provided by the PLL to obtain an active-high reset
	assign tft_reset_p=~reset_n;//Use this line with care! The TFT reset from the PLL is renamed on the way to this level; if the PLL is at this level, see the line above
	assign TFT_rgb={Disp_Red,Disp_Green,Disp_Blue};
//	assign TFT_clk=Disp_PCLK;Signal conversion; names and selection follow the declarations of each upper-level file
	assign TFT_pwm=1'b1;
	
	

endmodule
