`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2019/10/10 12:11:09
// Design Name: 
// Module Name: FX2_Stream_IN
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


module FX2_Stream_IN(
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
	fx2_pkt_end	//End-of-packet flag
);

	input reset_n;
	output [15:0]fx2_fdata;
	input fx2_flagb;
	input fx2_flagc;
	input fx2_ifclk;

	output [1:0]fx2_faddr;
	output fx2_sloe;
	output fx2_slwr;
	output fx2_slrd;
	output fx2_pkt_end;
	output fx2_clear;

	wire slrd_n;
	reg slwr_n;
	wire sloe_n;
	reg slrd_d_n;

	reg [15:0] data_out1;

	parameter stream_in_idle   = 1'b0;
	parameter stream_in_write  = 1'b1;

	reg current_stream_in_state;
	reg next_stream_in_state;
    
    assign fx2_clear = 0;
	assign fx2_slwr = slwr_n;
	assign fx2_slrd = slrd_n;
	assign fx2_sloe = sloe_n;
	assign fx2_pkt_end = 1'b1;
	assign fx2_fdata[15:0] = {data_out1[7:0],data_out1[15:8]};
	assign fx2_faddr = 2'b10;

	assign slrd_n = 1;
	assign sloe_n = 1;

	//write control signal generation
	always@(*)begin
		if((current_stream_in_state == stream_in_write) & (fx2_flagc == 1'b1))
			slwr_n <= 1'b0;
		else
			slwr_n <= 1'b1;
	end

	//Stream_IN mode state machine 
	always@(posedge fx2_ifclk, negedge reset_n) begin
		if(reset_n == 1'b0)
			current_stream_in_state <= stream_in_idle;
			  else
			current_stream_in_state <= next_stream_in_state;
	end

	//Stream_IN mode state machine combo
	always@(*) begin
		next_stream_in_state = current_stream_in_state;
		case(current_stream_in_state)
			stream_in_idle:begin
				if(fx2_flagc == 1'b1)
					next_stream_in_state = stream_in_write;
				else
					next_stream_in_state = stream_in_idle;
			end
			stream_in_write:begin
				if(fx2_flagc == 1'b0)
					next_stream_in_state = stream_in_idle;
				else
					next_stream_in_state = stream_in_write;
			end
			default:
				next_stream_in_state = stream_in_idle;
		endcase
	end

	//data generator counter
	always@(posedge fx2_ifclk, negedge reset_n)begin
		if(reset_n == 1'b0)
			data_out1 <= 16'd0;
		else if(slwr_n == 1'b0)
			data_out1 <= data_out1 + 16'd1;
	end
	
	ila_0 ila (
        .clk(fx2_ifclk), // input wire clk
        .probe0(fx2_fdata), // input wire [15:0]  probe0  
        .probe1(fx2_faddr), // input wire [1:0]  probe1 
        .probe2(fx2_flagb), // input wire [0:0]  probe2 
        .probe3(fx2_flagc), // input wire [0:0]  probe3 
        .probe4(fx2_sloe), // input wire [0:0]  probe4 
        .probe5(fx2_slrd), // input wire [0:0]  probe5 
        .probe6(fx2_slwr) // input wire [0:0]  probe6
    );

endmodule
