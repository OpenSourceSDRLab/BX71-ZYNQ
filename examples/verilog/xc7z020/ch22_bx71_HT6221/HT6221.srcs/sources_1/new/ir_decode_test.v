//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2021/09/20 00:00:00
// Design Name: HT6221
// Module Name: ir_decode_test
// Project Name: HT6221
// Target Devices: xc7z020clg400-2
// Tool Versions: Vivado 2018.3
// Description: IR remote decode test top-level file
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module ir_decode_test(
	clk,
	reset_n,
  
	iIR
);

	input clk;   //System clock input, 50M
	input reset_n;  //Reset input, active low

	input iIR;      //Infrared input
	
	wire dec_done; //One infrared decode complete flag
	wire [15:0]ir_data;  //Decoded data
	wire [15:0]ir_addr;  //Decoded address
	
	ir_decode ir_decode(
		.clk(clk),
		.reset_n (reset_n),
		
		.iIR(iIR),
		
		.dec_done(dec_done),
		.ir_data (ir_data),
		.ir_addr (ir_addr)
	);
	
	vio_0 vio_0 (
		.clk (clk), // input wire clk
		.probe_in0(ir_data), // input wire [16 : 0] probe_in0
		.probe_in1(ir_addr)  // input wire [16 : 0] probe_in1
	);

endmodule
