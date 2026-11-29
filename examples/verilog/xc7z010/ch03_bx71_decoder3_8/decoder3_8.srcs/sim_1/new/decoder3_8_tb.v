//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2019/05/01 00:00:00
// Design Name: 
// Module Name: decoder3_8_tb
// Project Name: decoder3_8
// Target Devices: xc7z020clg400-2
// Tool Versions: Vivado 2018.3
// Description: Inputs from DIP switches SW2_SW0, outputs on the LEDs
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
`timescale 1ns / 1ns

module decoder3_8_tb;
	
	reg a;
	reg b;
	reg c;
	
	wire [7:0] out;
	
	decoder3_8 u1(
		.a(a),
		.b(b),
		.c(c),
		.out(out)
	);
	
	initial begin
		a = 0;b = 0;c = 0;//At time 0 all three inputs are 0
		#200;             //After a 200ns delay
		a = 0;b = 0;c = 1;//Input values at 200ns
		#200;		          //Another 200ns delay
		a = 0;b = 1;c = 0;//Input values at 400ns
		#200;             //Another 200ns delay
		a = 0;b = 1;c = 1;//Input values at 600ns
		#200;	
		a = 1;b = 0;c = 0;
		#200;
		a = 1;b = 0;c = 1;
		#200;		
		a = 1;b = 1;c = 0;
		#200;
		a = 1;b = 1;c = 1;
		#200;	
		$stop;            //Stop the simulation
	end

endmodule
