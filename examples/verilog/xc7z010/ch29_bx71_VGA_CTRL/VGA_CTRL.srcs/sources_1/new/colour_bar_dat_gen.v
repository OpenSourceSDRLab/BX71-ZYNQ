`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2023/03/31 09:44:00
// Design Name: 
// Module Name: colour_bar_dat_gen
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module colour_bar_dat_gen
//#(
//  parameter DISP_WIDTH  = 640,
//  parameter DISP_HEIGHT = 480
//)
(
	clk_50M,
	reset_n,
	
	disp_data_req,
	visible_hcount,
	visible_vcount,
	disp_data
);
  
	input clk_50M;   //System clock input
	input reset_n;  //Reset input, active low
	input disp_data_req;
	input [11:0]visible_hcount;
	input [11:0]visible_vcount;
	
	output reg[23:0]disp_data;
	
    parameter DISP_WIDTH  = 640;
    parameter DISP_HEIGHT = 480;
    
  //Define the colour codes
	localparam 
	BLACK		= 24'h000000, //Black 16'h0000
	BLUE		= 24'h0000FF, //Blue 16'h001F
	RED		= 24'hFF0000, //Red 16'hF800
	PURPPLE	= 24'hFF00FF, //Purple 16'hF81F
	GREEN		= 24'h00FF00, //Green 16'h07E0
	CYAN		= 24'h00FFFF, //Cyan 16'h07FF
	YELLOW	= 24'hFFFF00, //Yellow 16'hFFE0
	WHITE		= 24'hFFFFFF; //White 16'hFFFF
    
  //Define the default colour of each pixel block
	localparam 
    R0_C0 = BLACK,	 //Pixel block row 0 column 0
    R0_C1 = BLUE,	   //Pixel block row 0 column 1
    R1_C0 = RED,	   //Pixel block row 1 column 0
    R1_C1 = PURPPLE, //Pixel block row 1 column 1
    R2_C0 = GREEN,	 //Pixel block row 2 column 0
    R2_C1 = CYAN,	   //Pixel block row 2 column 1
    R3_C0 = YELLOW,	 //Pixel block row 3 column 0
    R3_C1 = WHITE;	 //Pixel block row 3 column 1

	wire R0_act;
	wire R1_act;
	wire R2_act;
	wire R3_act; 
	wire C0_act;
	wire C1_act;
	wire R0_C0_act;
	wire R0_C1_act;
	wire R1_C0_act;
	wire R1_C1_act;
	wire R2_C0_act;
	wire R2_C1_act;
	wire R3_C0_act;
	wire R3_C1_act;

	assign R0_act = visible_vcount >= 0                && visible_vcount < DISP_HEIGHT/4; //Scanning stripe row 0
	assign R1_act = visible_vcount >= DISP_HEIGHT/4    && visible_vcount < DISP_HEIGHT/2; //Scanning stripe row 1
	assign R2_act = visible_vcount >= DISP_HEIGHT/2    && visible_vcount < DISP_HEIGHT/4*3; //Scanning stripe row 2
	assign R3_act = visible_vcount >= DISP_HEIGHT/4*3  && visible_vcount < DISP_HEIGHT; //Scanning stripe row 3
	assign C0_act = visible_hcount >= 0                && visible_hcount < DISP_WIDTH/2; //Scanning stripe column 0
	assign C1_act = visible_hcount >= DISP_WIDTH/2    && visible_hcount < DISP_WIDTH; //Scanning stripe column 1

	assign R0_C0_act = disp_data_req && R0_act && C0_act;	//Flag: pixel block row 0 column 0 is being scanned
	assign R0_C1_act = disp_data_req && R0_act && C1_act;	//Flag: pixel block row 0 column 1 is being scanned
	assign R1_C0_act = disp_data_req && R1_act && C0_act;	//Flag: pixel block row 1 column 0 is being scanned
	assign R1_C1_act = disp_data_req && R1_act && C1_act;	//Flag: pixel block row 1 column 1 is being scanned
	assign R2_C0_act = disp_data_req && R2_act && C0_act;	//Flag: pixel block row 2 column 0 is being scanned
	assign R2_C1_act = disp_data_req && R2_act && C1_act;	//Flag: pixel block row 2 column 1 is being scanned
	assign R3_C0_act = disp_data_req && R3_act && C0_act;	//Flag: pixel block row 3 column 0 is being scanned
	assign R3_C1_act = disp_data_req && R3_act && C1_act;	//Flag: pixel block row 3 column 1 is being scanned
	
	always@(*)
		case({R3_C1_act,R3_C0_act,R2_C1_act,R2_C0_act,
				  R1_C1_act,R1_C0_act,R0_C1_act,R0_C0_act})
			8'b0000_0001:disp_data = R0_C0;
			8'b0000_0010:disp_data = R0_C1;
			8'b0000_0100:disp_data = R1_C0;
			8'b0000_1000:disp_data = R1_C1;
			8'b0001_0000:disp_data = R2_C0;
			8'b0010_0000:disp_data = R2_C1;
			8'b0100_0000:disp_data = R3_C0;
			8'b1000_0000:disp_data = R3_C1;
			default:disp_data = R0_C0;
		endcase
		
endmodule

