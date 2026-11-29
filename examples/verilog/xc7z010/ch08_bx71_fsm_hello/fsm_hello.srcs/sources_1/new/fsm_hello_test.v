//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2021/09/20 00:00:00
// Design Name: fsm_hello
// Module Name: fsm_hello_test
// Project Name: fsm_hello
// Target Devices: xc7z020clg400-2
// Tool Versions: Vivado 2018.3
// Description: Detect the string hello; the LED toggles on each detection
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module fsm_hello_test(
	clk,
	reset_n,

	uart_rx,
	led
);
  wire reset;
  assign reset=~reset_n;
	input clk;   //System clock input _50M
	input reset_n;   //Reset input, active low
  
	input uart_rx;   //UART input

	output led;  //LED Indicator LED
	reg led;
	
	wire [7:0]data;        //UART received data used as character input	
	wire data_valid;  //1byte Data receive complete flag

	wire check_ok;    //String detected flag

  //UART data as input of the string detector
	uart_byte_rx uart_byte_rx(
		.clk(clk),
		.reset_n(reset_n),

		.baud_set(3'd0),
		.uart_rx(uart_rx),
		
		.data_byte(data),
		.rx_done(data_valid)
	);
  
	fsm_hello fsm_hello(
		.clk(clk),
		.reset_n(reset_n),

		.data_valid(data_valid),
		.data_in(data),

		.check_ok(check_ok)
	);
	
	always@(posedge clk or posedge reset)
	if(reset)
		led <= 1'b0;
	else if(check_ok)
		led <= ~led;
	else
		led <= led; 

endmodule
