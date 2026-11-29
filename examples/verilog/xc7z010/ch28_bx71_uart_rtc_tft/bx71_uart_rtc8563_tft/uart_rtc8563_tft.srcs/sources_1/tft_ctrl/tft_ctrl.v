//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2019/05/01 00:00:00
// Design Name: 
// Module Name: tft_ctrl
// Project Name: tft_ctrl
// Target Devices: XC7A35T-2FGG484I
// Tool Versions: Vivado 2018.3
// Description: 5 inch/4.3-inch TFT controller, default 5 inch
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

`include "../define/define.v"

module tft_ctrl
(
	input            clk_ctrl       , //Clock input
	input            reset_n        , //Asynchronous reset, active low
  
	input     [15:0] disp_data      , //Data to display
  output           disp_data_req  , //
	output reg[11:0] visible_hcount , //TFT Visible-area horizontal counter
	output reg[11:0] visible_vcount , //TFT Visible-area vertical counter
  output reg       frame_begin    , //Start-of-frame flag, clk_ctrl clock domain

	output    [15:0] TFT_rgb        , //TFT Data output
	output reg       TFT_hs         , //TFT Horizontal sync signal
	output reg       TFT_vs         , //TFT Vertical sync signal
	output           TFT_clk        , //TFT Pixel clock
	output           TFT_de         , //TFT Data enable
	output           TFT_pwm          //TFT Backlight control
);

`include "tft_timing_parameter.vh"
//Start and end counts of the visible area
localparam H_DATA_BEGIN = H_Sync_Pulse + H_Back_Porch + H_Left_Border - 1'b1;
localparam H_DATA_END   = H_Visible_Area + H_Sync_Pulse + H_Back_Porch + H_Left_Border - 1'b1;
localparam V_DATA_BEGIN	= V_Sync_Pulse + V_Back_Porch + V_Top_Border - 1'b1;
localparam V_DATA_END   = V_Visible_Area + V_Sync_Pulse + V_Back_Porch + V_Top_Border - 1'b1;

  reg       visible_flag;   //Visible area
	reg [11:0]hcount;         //Horizontal count
	reg [11:0]vcount;	        //Vertical count
	wire      hcount_ov;      //Horizontal counter full
	wire      vcount_ov;      //Vertical counter full
  reg       TFT_vs_dly1;    //TFT Vertical sync delayed by one cycle

	assign TFT_clk  = clk_ctrl;
  assign TFT_de   = visible_flag;
	assign TFT_pwm  = reset_n;
	assign TFT_rgb  = visible_flag ? disp_data : 16'h0000; 

  assign disp_data_req = visible_flag;
	
	//TFT Driver part
	//Horizontal count
	assign hcount_ov = (hcount == H_Whole_Line - 1'b1)?1'b1:1'b0;

	always@(posedge clk_ctrl or negedge reset_n)
	begin
		if(!reset_n)
			hcount <= 12'd0;
		else if(hcount_ov)
			hcount <= 12'd0;
		else 
			hcount <= hcount + 1'b1;
	end

	//Vertical count
	assign vcount_ov = (vcount == V_Whole_Frame - 1'b1)?1'b1:1'b0;

	always@(posedge clk_ctrl or negedge reset_n)
	begin
		if(!reset_n)
			vcount <= 12'd0;
		else if(hcount_ov)
		begin
			if(vcount_ov)
				vcount <= 12'd0;
			else 
				vcount <= vcount + 1'b1;		
		end
		else
		vcount <= vcount;	
	end

	always@(posedge clk_ctrl or negedge reset_n)
	begin
		if(!reset_n)
			TFT_hs <= 1'b0;
		else if(hcount == H_Sync_Pulse - 1'b1)
			TFT_hs <= 1'b1;
		else if(hcount == H_Whole_Line - 1'b1)
			TFT_hs <= 1'b0;
    else
      TFT_hs <= TFT_hs;
	end

	always@(posedge clk_ctrl or negedge reset_n)
	begin
		if(!reset_n)
			TFT_vs <= 1'b0;
		else if(hcount_ov && vcount == V_Sync_Pulse - 1'b1)
			TFT_vs <= 1'b1;
		else if(hcount_ov && vcount == V_Whole_Frame - 1'b1)
			TFT_vs <= 1'b0;
    else
      TFT_vs <= TFT_vs;
	end

	always@(posedge clk_ctrl or negedge reset_n)
	begin
		if(!reset_n)
			visible_flag <= 1'b0;
		else if((vcount >= V_DATA_BEGIN) && (vcount < V_DATA_END))
      if((hcount >= H_DATA_BEGIN) && (hcount < H_DATA_END))
        visible_flag <= 1'b1;
      else
        visible_flag <= 1'b0;
    else
      visible_flag <= 1'b0;
	end

	always@(posedge clk_ctrl or negedge reset_n)
	begin
		if(!reset_n)
			visible_hcount <= 1'b0;
		else if((hcount >= H_DATA_BEGIN) && (hcount < H_DATA_END))
			visible_hcount <= hcount - H_DATA_BEGIN;
		else
			visible_hcount <= 1'b0;
	end   
  
	always@(posedge clk_ctrl or negedge reset_n)
	begin
		if(!reset_n)
			visible_vcount <= 1'b0;
		else if((vcount >= V_DATA_BEGIN) && (vcount < V_DATA_END))
      visible_vcount <= vcount - V_DATA_BEGIN;
		else
			visible_vcount <= 1'b0;
	end 

	always@(posedge clk_ctrl)
	begin
    TFT_vs_dly1 <= TFT_vs;
  end

	always@(posedge clk_ctrl or negedge reset_n)
	begin
		if(!reset_n)
			frame_begin <= 1'b0;
		else if(!TFT_vs_dly1 && TFT_vs)
			frame_begin <= 1'b1;
		else
			frame_begin <= 1'b0;
	end
	
endmodule 