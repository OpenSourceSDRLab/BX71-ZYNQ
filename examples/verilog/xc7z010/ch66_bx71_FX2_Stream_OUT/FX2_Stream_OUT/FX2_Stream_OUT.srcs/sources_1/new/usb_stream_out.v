`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2019/09/28 20:00:18
// Design Name: 
// Module Name: usb_stream_out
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

module usb_stream_out(
	clk,
	fx2_fdata, //  FX2 SlaveFIFO data lines of the USB2.0 chip
	fx2_faddr, //  FX2 FIFO address lines of the SlaveFIFO of the USB2.0 chip
	fx2_slrd,  //  FX2 SlaveFIFO read control of the USB2.0 chip, active low
	fx2_slwr,  //  FX2 SlaveFIFO write control of the USB2.0 chip, active low
	fx2_sloe,  //  FX2 SlaveFIFO output enable of the USB2.0 chip, active low
	fx2_flagc, //  FX2 Endpoint 6 full flag of the USB2.0 chip
	fx2_flagb, //  FX2 Endpoint 2 empty flag of the USB2.0 chip
	fx2_ifclk, //  FX2 Interface clock of the USB2.0 chip
	fx2_pkt_end,	//End-of-packet flag
	fx2_slcs,
	reset_n,
	data_out,	//USB data received through the FPGA
	data_valid,	//Valid flag of the USB data received through the FPGA
	source_ready	//Permission from the external data consumer: e.g. when the FPGA buffer FIFO has room for one USB frame, data may be read from the Slave FIFO.
);
input clk;
input reset_n;
input [15:0]fx2_fdata;
input fx2_flagb;
input fx2_flagc;
input fx2_ifclk;

output [1:0]fx2_faddr;
output fx2_sloe;
output fx2_slwr;
output fx2_slrd;
output fx2_pkt_end;
output fx2_slcs;
	
output reg [15:0] data_out;
output reg data_valid;

input source_ready;

reg slrd_n;
reg slwr_n;
reg sloe_n;

reg [1:0]faddr_n;

parameter [1:0] stream_out_idle       = 2'd0;
parameter [1:0] stream_out_read       = 2'd1;
parameter [1:0] stream_out_wait       = 2'd2;

reg [1:0]current_stream_out_state;
reg [1:0]next_stream_out_state;

assign fx2_slwr = 1;
assign fx2_slrd = slrd_n;
assign fx2_sloe = sloe_n;
assign fx2_faddr = 2'b00;
assign fx2_pkt_end = 1'b1;
assign fx2_slcs = 1'b0;

//Output the USB data stream to other logic
always@(posedge fx2_ifclk)begin
	data_out <= fx2_fdata;
	data_valid <= ~slrd_n;
end


//Generate the Slave FIFO read request
always@(*)begin
	if((current_stream_out_state == stream_out_read) & (fx2_flagb == 1'b1))begin
		slrd_n = 1'b0;
		sloe_n = 1'b0;
	end else begin
		slrd_n = 1'b1;
		sloe_n = 1'b1;
	end
end	

//Two-process state machine: current/next state update
always@(posedge fx2_ifclk, negedge reset_n) begin
	if(reset_n == 1'b0)
		current_stream_out_state <= stream_out_wait;
	else
		current_stream_out_state <= next_stream_out_state;
end

//Two-process state machine: state transitions
always@(*) begin
	next_stream_out_state = current_stream_out_state;
	case(current_stream_out_state)
		stream_out_wait:begin	//Wait until the data consumer allows new data to be read from USB
			if(source_ready)
				next_stream_out_state = stream_out_idle;
			else
				next_stream_out_state = stream_out_wait;
		end
		stream_out_idle:begin	//Wait until endpoint 2 of the FX2 Slave FIFO is not empty
			if(fx2_flagb == 1'b1)
				next_stream_out_state = stream_out_read;
			else
				next_stream_out_state = stream_out_idle;
		end
		stream_out_read:begin	//Read data from endpoint 2
			if(fx2_flagb == 1'b0)
				next_stream_out_state = stream_out_wait;
			else
				next_stream_out_state = stream_out_read;
		end
		default: 
			next_stream_out_state = stream_out_wait;
	endcase		
end

ila_0 ila (
	.clk(clk), // input wire clk
	.probe0(fx2_fdata), // input wire [15:0]  probe0  
	.probe1(fx2_faddr), // input wire [1:0]  probe1 
	.probe2(fx2_flagb), // input wire [0:0]  probe2 
	.probe3(fx2_flagc), // input wire [0:0]  probe3 
	.probe4(fx2_sloe), // input wire [0:0]  probe4 
	.probe5(fx2_slrd), // input wire [0:0]  probe5 
	.probe6(fx2_slwr), // input wire [0:0]  probe6 
	.probe7(data_valid), // input wire [0:0]  probe7 
	.probe8(data_out) // input wire [15:0]  probe8
);

endmodule
