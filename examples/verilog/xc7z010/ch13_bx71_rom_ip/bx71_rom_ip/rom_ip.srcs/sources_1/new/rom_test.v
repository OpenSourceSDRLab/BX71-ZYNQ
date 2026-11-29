//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2021/09/20 00:00:00
// Design Name: 
// Module Name: rom_test
// Project Name: 
// Target Devices: xc7z020clg400-2
// Tool Versions: Vivado 2018.3
// Description: Generate one beat of music
// Description:rom_ip Top level: takes the base signals and runs the ROM with ILA
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

//`define DIST_MEM
`define BLK_MEM

module rom_test(
	clk,
	reset_n
);
	wire reset=~reset_n;
	input clk;       //System clock input, 50M
	input reset_n;      //Reset input, active low
	
	wire [7:0]dout;     //rom Output data
	wire [7:0]dout_reg; //rom Output data
	
	reg [7:0]addr;

`ifdef DIST_MEM
/*generated from logic resources rom*/

	dist_mem_rom_ip rom (
		.a(addr),  // input wire [7 : 0] a
		.clk(clk),  // input wire clk
		.spo(dout),  // output wire [7 : 0] spo
		.qspo(dout_reg)   // output wire [7 : 0] qspo
	);
  
	ila_0 ila_0 (
		.clk(clk), // input wire clk

		.probe0(addr), // input wire [7:0]  probe0
		.probe1(dout), // input wire [7:0]  probe1  
		.probe2(dout_reg)  // input wire [7:0]  probe2
	);

`elsif BLK_MEM
/*generated from block RAM (hardware resources) rom*/

	blk_mem_rom_ip rom (
		.clka(clk), // input wire clka
		.addra(addr), // input wire [7 : 0] addra
		.douta(dout)  // output wire [7 : 0] douta
	);

	ila_0 ila_0 (
		.clk(clk), // input wire clk

		.probe0(addr), // input wire [7:0]  probe0
		.probe1(dout), // input wire [7:0]  probe1  
		.probe2(8'd0)  // input wire [7:0]  probe2
	);

`endif

	always@(posedge clk or posedge reset)
		if(reset)
			addr <= 8'd0;
		else 
			addr <= addr + 1'b1;

endmodule
