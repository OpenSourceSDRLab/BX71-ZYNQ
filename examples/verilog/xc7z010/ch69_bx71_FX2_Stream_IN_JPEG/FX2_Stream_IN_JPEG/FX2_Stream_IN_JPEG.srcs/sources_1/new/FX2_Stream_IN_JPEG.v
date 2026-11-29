`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2019/10/10 13:57:20
// Design Name: 
// Module Name: FX2_Stream_IN_JPEG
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

module FX2_Stream_IN_JPEG(
	reset_n,
	fx2_fdata, //  FX2 SlaveFIFO data lines of the USB2.0 chip
	fx2_faddr, //  FX2 FIFO address lines of the SlaveFIFO of the USB2.0 chip
	fx2_slrd,  //  FX2 SlaveFIFO read control of the USB2.0 chip, active low
	fx2_slwr,  //  FX2 SlaveFIFO write control of the USB2.0 chip, active low
	fx2_sloe,  //  FX2 SlaveFIFO output enable of the USB2.0 chip, active low
	fx2_flagc, //  FX2 Endpoint 6 full flag of the USB2.0 chip
	fx2_flagb, //  FX2 Endpoint 2 empty flag of the USB2.0 chip
	fx2_ifclk, //  FX2 Interface clock of the USB2.0 chip
	fx2_clear, //  FX2 Clear signal of the USB2.0 chip
	fx2_pkt_end,	//End-of-packet flag
	fx2_slcs	
);

	input reset_n;
	output [15:0]fx2_fdata;
	input fx2_flagb;
	input fx2_flagc;
	input fx2_ifclk;
    output fx2_clear;
    
	output [1:0]fx2_faddr;
	output fx2_sloe;
	output fx2_slwr;
	output fx2_slrd;
	output fx2_pkt_end;
	output fx2_slcs;
	
	wire [15:0]fifo_wrdata;
	reg fifo_wrreq;
	wire [10:0]fifo_usedw;

	reg [13:0]rom_address;
	assign fx2_clear = 0;
	
	//Instantiate the USB Stream in data transmit module
	usb_stream_in usb_stream_in(
		.fx2_fdata(fx2_fdata),                               
		.fx2_faddr(fx2_faddr),                               
		.fx2_slrd(fx2_slrd),                                
		.fx2_slwr(fx2_slwr),                                
		.fx2_sloe(fx2_sloe), 
		.fx2_flagc(fx2_flagc),                               
		.fx2_flagb(fx2_flagb),                               
		.fx2_ifclk(fx2_ifclk),  
		.fx2_pkt_end(fx2_pkt_end),		
		.fx2_slcs(fx2_slcs),	
		.reset_n(reset_n),
		.fifo_wrdata(fifo_wrdata),
		.fifo_wrreq(fifo_wrreq),
		.fifo_usedw(fifo_usedw)
	);
	
	rom rom(
        .clka(fx2_ifclk),     // input wire clka
        .ena(1'b1),           // input wire ena
        .addra(rom_address),  // input wire [13 : 0] addra
        .douta(fifo_wrdata)   // output wire [15 : 0] douta
    );
	
	always@(posedge fx2_ifclk, negedge reset_n)
	if(!reset_n)begin
		fifo_wrreq <= 0;
		rom_address <= 0;
	end
	else if(fifo_usedw < 512)begin
		fifo_wrreq <= 1;
		if(rom_address >= 10239)
			rom_address <= 0;
		else
			rom_address <= rom_address + 1'b1;
	end
	else
		fifo_wrreq <= 0;

endmodule
