`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2019/09/29 13:26:58
// Design Name: 
// Module Name: usb_stream_out_tb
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


module usb_stream_out_tb;
reg [15:0] fx2_fdata;
	reg fx2_flagb;
	reg fx2_flagc;
	reg fx2_ifclk;
	reg reset_n;

	wire [15:0]  fifo_q;
	wire [1:0]  fx2_faddr;
	wire fx2_sloe;
	wire fx2_slrd;
	wire fx2_slwr;

	reg source_ready;
	
	wire [15:0] usb_data;
	wire usb_data_valid;
	
	wire fifo_empty;
	wire [11:0]fifo_usedw;
	reg fifo_rdreq;
	
	//Instantiate the USB Stream OUT data read module
	usb_stream_out usb_ctl(
		.fx2_fdata(fx2_fdata),                               
		.fx2_faddr(fx2_faddr),                               
		.fx2_slrd(fx2_slrd),                                
		.fx2_slwr(fx2_slwr),                                
		.fx2_sloe(fx2_sloe), 
		.fx2_flagc(fx2_flagc),                               
		.fx2_flagb(fx2_flagb),                               
		.fx2_ifclk(fx2_ifclk),                                 
		.reset_n(reset_n),
		.data_out(usb_data),
		.data_valid(usb_data_valid),
		.source_ready(source_ready)
	);

	//Instantiate a FIFO for the data read from USB
	fifo fifo(
		.clk(fx2_ifclk),
		.srst(!reset_n),
		.din(usb_data),
		.rd_en(fifo_rdreq),
		.wr_en(usb_data_valid),
		.empty(fifo_empty),
		.full(),
		.dout(fifo_q),
		.data_count(fifo_usedw)
	);

	//Generate the USB clock
	initial fx2_ifclk = 1;
	always #10 fx2_ifclk = !fx2_ifclk;

	initial begin                                                  
		reset_n = 0;
		fx2_flagb = 0;
		#200;
		reset_n = 1;
		#2000;
		
		USB_TRANSFER_DATA(512);
		
		#2000;
		USB_TRANSFER_DATA(512);		
		
		
		#2000;
		USB_TRANSFER_DATA(512);		
		
		
		#2000;
		USB_TRANSFER_DATA(512);	
		
		#2000;
		USB_TRANSFER_DATA(512);	
		
		#2000;
		USB_TRANSFER_DATA(512);			
		
		#2000;
		USB_TRANSFER_DATA(512);		
		#20000;
		$stop;
	end 

	//A counter models the rate at which the consuming logic reads data from the FIFO
	reg [12:0]cnt;
	always@(posedge fx2_ifclk or negedge reset_n)
	if(!reset_n)
		cnt <= 0;
	else
		cnt <= cnt + 1'b1;
		
	//cnt Above 7000, read data from the FIFO according to fifo_usedw
	always@(posedge fx2_ifclk or negedge reset_n)
	if(!reset_n)
		fifo_rdreq <= 0;
	else if(cnt > 7000)begin
		if(fifo_usedw >= 2)
			fifo_rdreq <= 1;
		else
			fifo_rdreq <= 0;
	end
	
	//When less than half the fifo (2048 bytes) is free, pull source_ready low to pause the next USB read
	always@(posedge fx2_ifclk or negedge reset_n)
	if(!reset_n)
		source_ready <= 0;
	else if(fifo_usedw >= 2047)
		source_ready <= 0;
	else
		source_ready <= 1;
		
	//Generate simulated USB test data	
	task USB_TRANSFER_DATA;
		input [9:0] datanum;
		reg [9:0]cnt;
		begin
			cnt = 0;
			#200;
			fx2_flagb = 1;
			fx2_fdata = 0;
			cnt = 0;
			while(cnt < datanum - 1)begin
				@(posedge fx2_ifclk)begin
					if((!fx2_sloe) && (!fx2_slrd))begin
						fx2_fdata <= fx2_fdata + 1;
						cnt <= cnt + 1;
					end
					else begin
						fx2_fdata <= fx2_fdata;
					end
				end
			end
			cnt = 0;
			fx2_flagb = 0;
		end
	endtask

endmodule
