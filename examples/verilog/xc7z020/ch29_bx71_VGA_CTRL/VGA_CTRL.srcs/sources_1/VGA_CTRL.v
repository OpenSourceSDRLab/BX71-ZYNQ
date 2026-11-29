/*============================================================================
*
*  LOGIC CORE:          VGA Driver module		
*  MODULE NAME:         VGA_CTRL()
*  Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
*  REVISION HISTORY:  
*
*    Revision 1.0  01/01/2016     Description: Initial Release.
*
*  FUNCTIONAL DESCRIPTION:
===========================================================================*/
module VGA_CTRL(
	Clk25M,	//System input clock 25MHZ
	Rst_n,	//Reset input, active low
	data_in,	//Data to display
	hcount,		//VGA Horizontal scan counter
	vcount,		//VGA Vertical scan counter
	VGA_RGB,	//VGA Data output
	VGA_HS,		//VGA Horizontal sync signal
	VGA_VS,		//VGA Vertical sync signal
	VGA_BLK,		//VGA Vertical blanking signal
	VGA_CLK		//VGA DAC Output clock
);
			
	//----------------Module inputs----------------
	input  Clk25M;          //System input clock 25MHZ
	input  Rst_n;
	input  [23:0]data_in;     //Data to display

	//----------------Module outputs----------------
	output [9:0]hcount;
	output [9:0]vcount;
	output [23:0]VGA_RGB;  //VGA Data output
	output VGA_HS;           //VGA Horizontal sync signal
	output VGA_VS;           //VGA Vertical sync signal
	output VGA_BLK;		//VGA Vertical blanking signal
	output VGA_CLK;		//VGA DAC Output clock
	
	//Invert the VGA controller clock for use as the DAC data latch signal
	assign VGA_CLK = ~Clk25M;

	//----------------Internal register definitions----------------
	reg [9:0] hcount_r;     //VGA Horizontal scan counter
	reg [9:0] vcount_r;     //VGA Vertical scan counter
	//----------------Internal wires----------------
	wire hcount_ov;
	wire vcount_ov;
	wire dat_act;//Active display area

	//VGA Horizontal and vertical timing parameter table
	parameter VGA_HS_end=10'd95,
				 hdat_begin=10'd143,
				 hdat_end=10'd783,
				 hpixel_end=10'd799,
				 VGA_VS_end=10'd1,
				 vdat_begin=10'd34,
				 vdat_end=10'd514,
				 vline_end=10'd524;

	assign hcount=dat_act?(hcount_r-hdat_begin):10'd0;
	assign vcount=dat_act?(vcount_r-vdat_begin):10'd0;

	//**********************VGA Driver part**********************
	//Horizontal scan
	always@(posedge Clk25M or negedge Rst_n)
	if(!Rst_n)
		hcount_r<=10'd0;
	else if(hcount_ov)
		hcount_r<=10'd0;
	else
		hcount_r<=hcount_r+10'd1;

	assign hcount_ov=(hcount_r==hpixel_end);

	//Vertical scan
	always@(posedge Clk25M or negedge Rst_n)
	if(!Rst_n)
		vcount_r<=10'd0;
	else if(hcount_ov) begin
		if(vcount_ov)
			vcount_r<=10'd0;
		else
			vcount_r<=vcount_r+10'd1;
	end
	else 
		vcount_r<=vcount_r;
		
	assign 	vcount_ov=(vcount_r==vline_end);

	//Data and sync outputs
	assign dat_act=((hcount_r>=hdat_begin)&&(hcount_r<hdat_end))
					&&((vcount_r>=vdat_begin)&&(vcount_r<vdat_end));
					
	assign VGA_BLK = dat_act;
					
	assign VGA_HS=(hcount_r>VGA_HS_end);
	assign VGA_VS=(vcount_r>VGA_VS_end);
	assign VGA_RGB=(dat_act)?data_in:24'h000000;
		
endmodule 
