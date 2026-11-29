`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
//
// Create Date: 2019/08/14 10:25:01
// Design Name: 
// Module Name: fx2_stream_in_ov5640_jpeg
// Project Name: fx2_stream_in_ov5640_jpeg
// Target Devices:
// Tool Versions: 2018.3
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module fx2_stream_in_ov5640_jpeg(
    sys_clk,
	sys_rst_n,

	fx2_fdata,     //  FX2 SlaveFIFO data lines of the USB2.0 chip
	fx2_faddr,     //  FX2 FIFO address lines of the SlaveFIFO of the USB2.0 chip
	fx2_slrd,      //  FX2 SlaveFIFO read control of the USB2.0 chip, active low
	fx2_slwr,      //  FX2 SlaveFIFO write control of the USB2.0 chip, active low
	fx2_sloe,      //  FX2 SlaveFIFO output enable of the USB2.0 chip, active low
	fx2_flagc,     //  FX2 Endpoint 6 full flag of the USB2.0 chip
	fx2_flagb,     //  FX2 Endpoint 2 empty flag of the USB2.0 chip
	fx2_ifclk,     //  FX2 Interface clock of the USB2.0 chip
	fx2_pkt_end,   //  End-of-packet flag
	fx2_clear, //  FX2 Clear signal of the USB2.0 chip
	fx2_slcs,      //  FX2 SlaveFIFO chip select of the USB2.0 chip, active low
	
	cmos_sclk,
	cmos_sdat,
	cmos_vsync,
	cmos_href,
	cmos_pclk,
	cmos_xclk,
	cmos_data,
	cmos_rst_n
);
    input sys_clk;
	input sys_rst_n;
	
//	(*mark_debug = "true"*)
	input fx2_flagb;
	input fx2_flagc;
	input fx2_ifclk;
	output [15:0] fx2_fdata;
	output [1:0]fx2_faddr;
	output fx2_sloe;
	output fx2_slwr;
	output fx2_slrd;
	output fx2_pkt_end;
	output fx2_slcs;
	output fx2_clear;
	
	//cmos interface
	output		cmos_sclk;
	inout		cmos_sdat;
	input		cmos_vsync;
	input		cmos_href;
	input		cmos_pclk;
	output		cmos_xclk;
	input [7:0]	cmos_data;
	output      cmos_rst_n;
	
	wire clk50M;
    wire locked;
   	wire [14:0] fifo_wrusedw;
	wire pclk_bufg_o;
	wire Init_Done; 
	assign fx2_slcs = 0;
	assign fx2_clear = 0;
    
    pll pll_inst(
        .c0(clk50M),        // output c0
        .c1(cmos_xclk),     // output c1
        .reset(!sys_rst_n),   // input reset
        .locked(locked),    // output locked
        .clk_in1(sys_clk)   // input clk_in1
    );
    

	cmos_init cmos_init(
        .Clk(clk50M),
        .Rst_n(locked),
        .Init_Done(Init_Done),
        .cmos_rst_n(cmos_rst_n),
        .i2c_sclk(cmos_sclk),
        .i2c_sdat(cmos_sdat)
    );
	 BUFG BUFG_inst (
    .O(pclk_bufg_o ), // 1-bit output: Clock output
    .I(cmos_pclk )  // 1-bit input: Clock input
  );
	//Instantiate the USB Stream in data read module
	usb_stream_in usb_stream_in(
		.fx2_fdata(fx2_fdata),                               
		.fx2_faddr(fx2_faddr),                               
		.fx2_slrd(fx2_slrd),                                
		.fx2_slwr(fx2_slwr),                                
		.fx2_sloe(fx2_sloe), 
		.fx2_flagc(fx2_flagc),                               
		.fx2_flagb(fx2_flagb),                               
		.fx2_ifclk(fx2_ifclk),
		.reset_n(Init_Done),
		.fx2_pkt_end(fx2_pkt_end),
		.fifo_wrdata(cmos_data),
		.fifo_wrreq(cmos_href),
		.fifo_wrclk(pclk_bufg_o),
		.fifo_wrusedw(fifo_wrusedw)
	);
	
endmodule
