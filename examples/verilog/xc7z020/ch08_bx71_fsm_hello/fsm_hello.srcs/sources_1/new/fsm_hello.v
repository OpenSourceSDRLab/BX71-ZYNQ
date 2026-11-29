//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2021/09/20 00:00:00
// Design Name: 
// Module Name: fsm_hello
// Project Name: 
// Target Devices: xc7z020clg400-2
// Tool Versions: Vivado 2018.3
// Description: Detect the string hello and pulse one clock cycle on each detection check_ok
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module fsm_hello(
	clk,
	reset_n,

	data_valid,
	data_in,

	check_ok
);
  wire reset;
	input clk;          //Module global clock input, 50M
	input reset_n;         //Reset input, active low
	assign reset=~reset_n;
	
	input data_valid; //Input character valid
	input [7:0]data_in;    //Character data input
	
	output check_ok;   //String detected flag
	reg check_ok;
	
	localparam
		CHECK_h= 5'b0_0001,
		CHECK_e= 5'b0_0010,
		CHECK_l1= 5'b0_0100,
		CHECK_l2= 5'b0_1000,
		CHECK_o= 5'b1_0000;

	reg [4:0]state;
	
	always@(posedge clk or posedge reset)
	if(reset)begin
		check_ok <= 1'b0;
		state <= CHECK_h;
	end
	else begin
		case(state)
			CHECK_h:
				begin
				check_ok <= 1'b0;
				if(data_valid && data_in == "h") 
				state <= CHECK_e;
				else
				state <= CHECK_h;
				end

			CHECK_e:
				if(data_valid && data_in == "e") 
				state <= CHECK_l1;
				else if(data_valid && data_in == "h")
				state <= CHECK_e;
				else if(data_valid)
				state <= CHECK_h;
				else
				state <= CHECK_e;
					
			CHECK_l1:
				if(data_valid && data_in == "l")
				state <= CHECK_l2;
				else if(data_valid && data_in == "h")
				state <= CHECK_e;
				else if(data_valid)
				state <= CHECK_h;
				else
				state <= CHECK_l1;
					
			CHECK_l2:
				if(data_valid && data_in == "l")
				state <= CHECK_o;
				else if(data_valid && data_in == "h")
				state <= CHECK_e;
				else if(data_valid)
				state <= CHECK_h;
				else
				state <= CHECK_l2;
					
			CHECK_o:
				if(data_valid && data_in == "h")
				state <= CHECK_e;
				else if(data_valid)begin
					state <= CHECK_h;
					if(data_in == "o")
						check_ok <= 1'b1;
					else
						check_ok <= 1'b0;
				end
				else
					state <= CHECK_o;
				
			default:state <= CHECK_h;
		endcase		
	end

endmodule
