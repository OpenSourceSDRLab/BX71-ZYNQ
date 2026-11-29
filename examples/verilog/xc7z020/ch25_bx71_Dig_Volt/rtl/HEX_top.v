/***************************************************
*	Module Name		:	HEX_top		   
*	Target Device	:	XC7Z020clg400-2
*	Tool versions	:	VIVADO 2018.3
*	Create Date		:	2021-09-20
*	Revision		   :	v1.0
*	Description		:  Three-wire 7-segment display top-level design
**************************************************/

module HEX_top(
	Clk,
	Rst_n,
	disp_data,
	SH_CP,
	ST_CP,
	DS
);

	input Clk;	//50M
	input Rst_n;
	
	output SH_CP;	//shift clock
	output ST_CP;	//latch data clock
	output DS;	//shift serial data
	
	input [31:0]disp_data;
	wire [7:0] sel;//Digit select of the 7-segment display (selects the digit shown)
	wire [6:0] seg;//Segment select of the 7-segment display (content to show)	


	wire  [31:0] disp_data;
/*	
	ISSP ISSP(
		.probe(),
		.source(disp_data)
	);
	*/
	
	HEX8 HEX8(
		.Clk(Clk),
		.Rst_n(Rst_n),
		.En(1'b1),
		.disp_data(disp_data),
		.sel(sel),
		.seg(seg)
	);
	
	
	HC595_Driver HC595_Driver(
		.Clk(Clk),
		.Rst_n(Rst_n),
		.Data({1'b1,seg,sel}),
		.S_EN(1'b1),
		.SH_CP(SH_CP),
		.ST_CP(ST_CP),
		.DS(DS)
	);
	
endmodule
