/////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date   : 2019/05/01 00:00:00
// Module Name   : colour_bar_dat_gen
// Description   : Colour bar data generator
// 
// Dependencies  : 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
/////////////////////////////////////////////////////////////////////////////////

module colour_bar_dat_gen
#(
  parameter DISP_WIDTH  = 640,
  parameter DISP_HEIGHT = 480,
  parameter DATA_WIDTH  = 24  //16 or 24
)
(
  input      [11:0]          disp_h_addr,
  input      [11:0]          disp_v_addr,

  input                      disp_data_req,
  output reg [DATA_WIDTH-1:0]disp_data
);
  //Define the colour codes
  localparam 
    BLACK    = 24'h000000, //Black
    BLUE     = 24'h0000FF, //Blue
    RED      = 24'hFF0000, //Red
    PURPPLE  = 24'hFF00FF, //Purple
    GREEN    = 24'h00FF00, //Green
    CYAN     = 24'h00FFFF, //Cyan
    YELLOW   = 24'hFFFF00, //Yellow
    WHITE    = 24'hFFFFFF; //White
    
  //Define the default colour of each pixel block
  localparam 
    R0_C0 = BLACK,   //Pixel block row 0 column 0
    R0_C1 = BLUE,    //Pixel block row 0 column 1
    R1_C0 = RED,     //Pixel block row 1 column 0
    R1_C1 = PURPPLE, //Pixel block row 1 column 1
    R2_C0 = GREEN,   //Pixel block row 2 column 0
    R2_C1 = CYAN,    //Pixel block row 2 column 1
    R3_C0 = YELLOW,  //Pixel block row 3 column 0
    R3_C1 = WHITE;   //Pixel block row 3 column 1
  
  wire R0_act, R1_act, R2_act, R3_act;
  wire C0_act, C1_act;
  wire R0_C0_act, R0_C1_act;
  wire R1_C0_act, R1_C1_act;
  wire R2_C0_act, R2_C1_act;
  wire R3_C0_act, R3_C1_act;

  assign R0_act = disp_v_addr >= 0               && disp_v_addr < DISP_HEIGHT/4;   //Scanning stripe row 0
  assign R1_act = disp_v_addr >= DISP_HEIGHT/4   && disp_v_addr < DISP_HEIGHT/2;   //Scanning stripe row 1
  assign R2_act = disp_v_addr >= DISP_HEIGHT/2   && disp_v_addr < DISP_HEIGHT/4*3; //Scanning stripe row 2
  assign R3_act = disp_v_addr >= DISP_HEIGHT/4*3 && disp_v_addr < DISP_HEIGHT;     //Scanning stripe row 3
  assign C0_act = disp_h_addr >= 0               && disp_h_addr < DISP_WIDTH/2;    //Scanning stripe column 0
  assign C1_act = disp_h_addr >= DISP_WIDTH/2    && disp_h_addr < DISP_WIDTH;      //Scanning stripe column 1

  assign R0_C0_act = disp_data_req && R0_act && C0_act;  //Flag: pixel block row 0 column 0 is being scanned
  assign R0_C1_act = disp_data_req && R0_act && C1_act;  //Flag: pixel block row 0 column 1 is being scanned
  assign R1_C0_act = disp_data_req && R1_act && C0_act;  //Flag: pixel block row 1 column 0 is being scanned
  assign R1_C1_act = disp_data_req && R1_act && C1_act;  //Flag: pixel block row 1 column 1 is being scanned
  assign R2_C0_act = disp_data_req && R2_act && C0_act;  //Flag: pixel block row 2 column 0 is being scanned
  assign R2_C1_act = disp_data_req && R2_act && C1_act;  //Flag: pixel block row 2 column 1 is being scanned
  assign R3_C0_act = disp_data_req && R3_act && C0_act;  //Flag: pixel block row 3 column 0 is being scanned
  assign R3_C1_act = disp_data_req && R3_act && C1_act;  //Flag: pixel block row 3 column 1 is being scanned

  always@(*)
    case({R3_C1_act,R3_C0_act,R2_C1_act,R2_C0_act,
          R1_C1_act,R1_C0_act,R0_C1_act,R0_C0_act})
      8'b0000_0001:disp_data = (DATA_WIDTH == 16) ? {R0_C0[23:19],R0_C0[15:10],R0_C0[7:3]} : R0_C0;
      8'b0000_0010:disp_data = (DATA_WIDTH == 16) ? {R0_C1[23:19],R0_C1[15:10],R0_C1[7:3]} : R0_C1;
      8'b0000_0100:disp_data = (DATA_WIDTH == 16) ? {R1_C0[23:19],R1_C0[15:10],R1_C0[7:3]} : R1_C0;
      8'b0000_1000:disp_data = (DATA_WIDTH == 16) ? {R1_C1[23:19],R1_C1[15:10],R1_C1[7:3]} : R1_C1;
      8'b0001_0000:disp_data = (DATA_WIDTH == 16) ? {R2_C0[23:19],R2_C0[15:10],R2_C0[7:3]} : R2_C0;
      8'b0010_0000:disp_data = (DATA_WIDTH == 16) ? {R2_C1[23:19],R2_C1[15:10],R2_C1[7:3]} : R2_C1;
      8'b0100_0000:disp_data = (DATA_WIDTH == 16) ? {R3_C0[23:19],R3_C0[15:10],R3_C0[7:3]} : R3_C0;
      8'b1000_0000:disp_data = (DATA_WIDTH == 16) ? {R3_C1[23:19],R3_C1[15:10],R3_C1[7:3]} : R3_C1;
      default:disp_data = R0_C0;
    endcase

endmodule