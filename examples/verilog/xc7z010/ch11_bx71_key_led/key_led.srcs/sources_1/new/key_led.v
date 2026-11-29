//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2020/07/20 00:00:00
// Design Name: key_led
// Module Name: key_led
// Project Name: key_led
// Target Devices: xc7z020clg400-2
// Tool Versions: Vivado 2018.3
// Description: Four keys do increment, decrement, shift left and shift right, shown on 8 LEDs
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module key_led(
	clk,
	reset_n,
	key_in0,
	key_in1,
	key_in2,
	key_in3,
	led
);

	input clk;   //System clock input, 50M
	input reset_n;  //Reset input, active low
	input key_in0;  //Key 0 input, increment
	input key_in1;  //Key 1 input, decrement
	input key_in2;  //Key 0 input, shift left
	input key_in3;  //Key 1 input, shift right
	
	output [7:0]led;//led Data display
	
	wire key_flag0, key_state0;
	wire key_flag1, key_state1;
	wire key_flag2, key_state2;
	wire key_flag3, key_state3;
	wire key_add;
	wire key_sub;
	wire key_shift_l;
	wire key_shift_r;
  
	assign key_add = key_flag0 && (~key_state0);
	assign key_sub = key_flag1 && (~key_state1);
	assign key_shift_l = key_flag2 && (~key_state2);
	assign key_shift_r = key_flag3 && (~key_state3);

	key_filter key_filter0(
		.clk(clk),
		.reset_n(reset_n),
		.key_in(key_in0),
		.key_flag(key_flag0),
		.key_state(key_state0 )
	);
	
	key_filter key_filter1(
		.clk(clk),
		.reset_n(reset_n),
		.key_in(key_in1),
		.key_flag(key_flag1),
		.key_state (key_state1)
	);
  
  key_filter key_filter2(
		.clk(clk),
		.reset_n(reset_n),
		.key_in(key_in2),
		.key_flag(key_flag2),
		.key_state(key_state2)
	);

  key_filter key_filter3(
		.clk(clk),
		.reset_n(reset_n),
		.key_in(key_in3),
		.key_flag(key_flag3),
		.key_state(key_state3)
	);
	
	led_ctrl led_ctrl0(
		.clk(clk),
		.reset_n(reset_n),
		.key_add(key_add),
		.key_sub(key_sub),
		.key_shift_l(key_shift_l),
		.key_shift_r(key_shift_r),
		.led(led)
	);

endmodule
