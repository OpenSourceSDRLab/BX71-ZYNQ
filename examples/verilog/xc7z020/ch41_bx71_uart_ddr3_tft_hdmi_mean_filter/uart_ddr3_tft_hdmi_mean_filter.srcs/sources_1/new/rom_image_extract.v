/////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date   : 2019/05/01 00:00:00
// Module Name   : rom_image_extract
// Description   : Image rom read module
// 
// Dependencies  : 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
/////////////////////////////////////////////////////////////////////////////////

module rom_image_extract
#(
  parameter DISP_WIDTH     = 800, //Width of the whole display area
  parameter DISP_HEIGHT    = 480, //Height of the whole display area
  parameter IMG_WIDTH      = 160, //Image width
  parameter IMG_HEIGHT     = 120, //Image height
  parameter IMG_DATA_WIDTH = 16 , //Image pixel bit width
  parameter ROM_ADDR_WIDTH = 16   //Image ROM address width
)
(
  input                          clk            , //Clock input
  input                          reset          , //Reset signal

  input     [15:0]               img_disp_hbegin, //Column coordinate on the TFT of the image top-left pixel
  input     [15:0]               img_disp_vbegin, //Row coordinate on the TFT of the image top-left pixel
  input     [IMG_DATA_WIDTH-1:0] disp_back_color, //Background colour
  
  output reg[ROM_ADDR_WIDTH-1:0] rom_addr       , //Image ROM read address
  input     [IMG_DATA_WIDTH-1:0] rom_data       , //Image ROM read data

  input                          disp_data_vs   , //Frame sync
  input     [11:0]               disp_data_hcnt , //Visible-area horizontal counter
  input     [11:0]               disp_data_vcnt , //Visible-area vertical counter
  input                          disp_data_req  , //
  output    [IMG_DATA_WIDTH-1:0] disp_data        //Image data to display
);
  wire       h_exceed;
  wire       v_exceed;
  wire       img_h_disp;
  wire       img_v_disp;
  wire       img_disp;
  wire [15:0]hcount_max;
  reg        disp_data_vs_dly1;

  //Check whether the start position would make the display go out of range
  assign h_exceed = img_disp_hbegin + IMG_WIDTH  > DISP_WIDTH - 1'b1;
  assign v_exceed = img_disp_vbegin + IMG_HEIGHT > DISP_HEIGHT - 1'b1;
  //Handle the display area differently for each setting
  assign img_h_disp = h_exceed ? (disp_data_hcnt >= img_disp_hbegin && disp_data_hcnt < DISP_WIDTH):
                                 (disp_data_hcnt >= img_disp_hbegin && disp_data_hcnt < img_disp_hbegin + IMG_WIDTH);

  assign img_v_disp = v_exceed ? (disp_data_vcnt >= img_disp_vbegin && disp_data_vcnt < DISP_HEIGHT):
                                 (disp_data_vcnt >= img_disp_vbegin && disp_data_vcnt < img_disp_vbegin + IMG_HEIGHT);

  assign img_disp = disp_data_req && img_h_disp && img_v_disp;

  assign hcount_max = h_exceed ? (DISP_WIDTH - 1'b1):(img_disp_hbegin + IMG_WIDTH - 1'b1);

  always@(posedge clk)
    disp_data_vs_dly1 <= disp_data_vs;

  always@(posedge clk or posedge reset)
  begin
    if(reset)
      rom_addr <= 'd0;
    else if(!disp_data_vs && disp_data_vs_dly1)
      rom_addr <= 'd0; 
    else if(img_disp)
    begin
      if(disp_data_hcnt == hcount_max)
        rom_addr <= rom_addr + (img_disp_hbegin + IMG_WIDTH - hcount_max);
      else
        rom_addr <= rom_addr + 1'b1;
    end
    else
      rom_addr <= rom_addr;
  end

  assign disp_data = img_disp ? rom_data : disp_back_color;

endmodule