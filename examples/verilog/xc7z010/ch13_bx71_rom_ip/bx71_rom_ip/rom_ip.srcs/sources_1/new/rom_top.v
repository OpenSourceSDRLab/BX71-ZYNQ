//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2021/09/20 00:00:00
// Design Name: 
// Module Name: rom_top
// Project Name: 
// Target Devices: xc7z020clg400-2
// Tool Versions: Vivado 2018.3
// Description: rom_ip Project top level: clock and address in, data out, coordinating dist_men_rom_ip and blk_mem_rom_ip.
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
//`define DIST_MEM
`define BLK_MEM

module rom_top(
	clk,
  
	addr,
	dout
);

  input clk;  
  input [7:0]addr;
  output [7:0]dout;

`ifdef DIST_MEM

  dist_mem_rom_ip rom (
	.a(addr),  // input wire [7 : 0] a
	.clk(clk),  // input wire clk
	.spo(dout),  // output wire [7 : 0] spo
	.qspo()   // output wire [7 : 0] qspo
  );

`elsif BLK_MEM

  blk_mem_rom_ip rom (
    .clka(clk), // input wire clka
    .addra(addr), // input wire [7 : 0] addra
    .douta(dout)  // output wire [7 : 0] douta
  );

`endif

endmodule