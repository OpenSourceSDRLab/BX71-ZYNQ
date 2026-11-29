//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2021/09/20 00:00:00
// Design Name: key_led
// Module Name: key_led
// Project Name: key_led
// Target Devices: xc7z020clg400-2
// Tool Versions: Vivado 2018.3
// Description: Keys select add, subtract, shift left and shift right; the result is shown on 8 LEDs
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
`timescale 1ns / 1ns

module led_ctrl(
	clk,
	reset_n,

	key_add,
	key_sub,
	key_shift_l,
	key_shift_r,
	led
);
    wire reset;
	assign reset=~reset_n;
	input clk;      //Module working clock input, 50M
	input reset_n;     //Reset input, active low
	input key_add;     //Increment key
	input key_sub;     //Decrement key
	input key_shift_l; //Shift left key
	input key_shift_r; //Shift right key
	
	output [7:0]led;   //led Display
	
	reg [7:0]led;
	
	always@(posedge clk or posedge reset)
	if(reset)
		led <= 8'b0000_0000;
	else if(key_add)
		led <= led + 1'b1;
	else if(key_sub)
		led <= led - 1'b1;
	else if(key_shift_l)
		led <= (led << 1);
	else if(key_shift_r)
		led <= (led >> 1);
	else
		led <= led;
		
endmodule
