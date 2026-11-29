/////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2020/07/20 00:00:00
// Design Name: rom_image_tft
// Module Name: image_extract
// Project Name: rom_image_tft
// Target Devices: XC7A35T-2FGG484I
// Tool Versions: Vivado 2018.3
// Description: Image description: row/column control and colour output
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module image_extract
#(
  parameter H_Visible_area = 800, //Width of the whole display area
  parameter V_Visible_area = 480, //Height of the whole display area
  parameter IMG_WIDTH      = 160, //Image width
  parameter IMG_HEIGHT     = 120, //Image height
  parameter IMG_DATA_WIDTH = 16,  //Image pixel bit width
  parameter ROM_ADDR_WIDTH = 16   //Image ROM address width
)
(
  clk_ctrl,
  reset_n,
  img_disp_hbegin,
  img_disp_vbegin,
  disp_back_color,
  Frame_Begin,
  rom_addra,
  rom_data,
  disp_data_req,
  visible_hcount,
  visible_vcount,
  disp_data
);

  input                       clk_ctrl       ; //Clock input, same as the TFT clock
  input                       reset_n        ; //Reset, active low

  input  [15:0]               img_disp_hbegin; //Column coordinate on the TFT of the image top-left pixel
  input  [15:0]               img_disp_vbegin; //Row coordinate on the TFT of the image top-left pixel
  input  [IMG_DATA_WIDTH-1:0] disp_back_color; //Background colour
  
  output [ROM_ADDR_WIDTH-1:0] rom_addra      ; //Image ROM read address
  input  [IMG_DATA_WIDTH-1:0] rom_data       ; //Image ROM read data

  input                       Frame_Begin    ; //Start-of-frame flag, clk_ctrl clock domain
  input                       disp_data_req  ; //
  input  [11:0]               visible_hcount ; //TFT Visible-area horizontal counter
  input  [11:0]               visible_vcount ; //TFT Visible-area vertical counter
  output [IMG_DATA_WIDTH-1:0] disp_data      ; //Image data to display
  
  reg   [ROM_ADDR_WIDTH-1:0]  rom_addra      ; //Image ROM read address 
  
  wire       h_exceed;
  wire       v_exceed;
  wire       img_h_disp;
  wire       img_v_disp;
  wire       img_disp;
  wire [15:0]hcount_max;

  //Check whether the start position would make the display go out of range
  assign h_exceed = img_disp_hbegin + IMG_WIDTH  > H_Visible_area - 1'b1;
  assign v_exceed = img_disp_vbegin + IMG_HEIGHT > V_Visible_area - 1'b1;
  //Handle the display area differently for each setting
  assign img_h_disp = h_exceed ? (visible_hcount >= img_disp_hbegin && visible_hcount < H_Visible_area):
                                 (visible_hcount >= img_disp_hbegin && visible_hcount < img_disp_hbegin + IMG_WIDTH);  
  
  assign img_v_disp = v_exceed ? (visible_vcount >= img_disp_vbegin && visible_vcount < V_Visible_area):
                                 (visible_vcount >= img_disp_vbegin && visible_vcount < img_disp_vbegin + IMG_HEIGHT);
     
  assign img_disp = disp_data_req && img_h_disp && img_v_disp;
  
  assign hcount_max = h_exceed ? (H_Visible_area - 1'b1):(img_disp_hbegin + IMG_WIDTH - 1'b1);
     
  always@(posedge clk_ctrl or negedge reset_n)
  begin
    if(!reset_n)
      rom_addra <= 'd0;
    else if(Frame_Begin)
      rom_addra <= 'd0; 
    else if(img_disp)
    begin
      if(visible_hcount == hcount_max)
        rom_addra <= rom_addra + (img_disp_hbegin + IMG_WIDTH - hcount_max);
      else
        rom_addra <= rom_addra + 1'b1;
    end    
    else
      rom_addra <= rom_addra;
  end

  assign disp_data = img_disp ? rom_data : disp_back_color;

 endmodule