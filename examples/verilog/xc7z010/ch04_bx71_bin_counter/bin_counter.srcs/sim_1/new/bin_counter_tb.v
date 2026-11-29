//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2020/07/20 00:00:00
// Design Name: bin_counter
// Module Name: bin_counter_tb
// Project Name: bin_counter
// Target Devices: xc7z020clg400-2
// Tool Versions: Vivado 2018.3 
// Description: Test with a modified clock period: a counter blinks led0 with a 1 second period, captured with ILA
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

`timescale 1ns/1ns
`define CLOCK_PERIOD 20

module bin_counter_tb();
	reg clk;
	reg reset_n;
	wire led;
  
	defparam bin_counter_inst.MCNT = 24_999;

	bin_counter bin_counter_inst (
		.clk(clk),
		.reset_n(reset_n),
		.led(led)
	  );

	initial clk = 1;
	always #(`CLOCK_PERIOD/2) clk = ~clk;

	initial begin
		reset_n = 1'b0;
		#(`CLOCK_PERIOD *200 + 1);
		reset_n = 1'b1;
		#2000000000;
		$stop;
	end

endmodule