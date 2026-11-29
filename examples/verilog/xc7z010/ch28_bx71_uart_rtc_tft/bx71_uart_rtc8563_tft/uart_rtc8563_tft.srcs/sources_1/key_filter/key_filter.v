`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2019/05/01 00:00:00
// Design Name: 
// Module Name: key_filter
// Project Name: key_filter
// Target Devices: XC7A35T-2FGG484I
// Tool Versions: Vivado 2018.3
// Description: Key debounce state machine
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module key_filter(
  clk50M,
  reset_n,

  key_in,
  key_flag,
  key_state
);

	input      clk50M   ; //Module global clock input, 50M
	input      reset_n  ; //Reset input, active low
	input      key_in   ; //Key input

	output reg key_flag ; //Key flag
	output reg key_state; //Key state

	localparam
		IDLE		  = 4'b0001,
		FILTER0	  = 4'b0010,
		DOWN		  = 4'b0100,
		FILTER1 	= 4'b1000;

	reg [3:0]  state;  //State machine state
	reg [19:0] cnt;    //Counter
	reg        en_cnt; //Enable counter register
  reg        cnt_full;	

	reg  key_in_sync1;
  reg  key_in_sync2;
	reg  key_in_reg1;
  reg  key_in_reg2;
	wire key_in_pedge;
  wire key_in_nedge;

//Synchronise the asynchronous external input
	always@(posedge clk50M or negedge reset_n)
	if(!reset_n)begin
		key_in_sync1 <= 1'b0;
		key_in_sync2 <= 1'b0;
	end
	else begin
		key_in_sync1 <= key_in;
		key_in_sync2 <= key_in_sync1;	
	end
	
//Two D flip-flops store the input level (already in the system clock domain) at two consecutive rising edges
	always@(posedge clk50M or negedge reset_n)
	if(!reset_n)begin
		key_in_reg1 <= 1'b0;
		key_in_reg2 <= 1'b0;
	end
	else begin
		key_in_reg1 <= key_in_sync2;
		key_in_reg2 <= key_in_reg1;	
	end

//Generate edge signals	
	assign key_in_nedge = !key_in_reg1 & key_in_reg2;
	assign key_in_pedge = key_in_reg1 & (!key_in_reg2);

//Key debounce state machine	
	always@(posedge clk50M or negedge reset_n)
	if(!reset_n)begin
		en_cnt <= 1'b0;
		state <= IDLE;
		key_flag <= 1'b0;
		key_state <= 1'b1;
	end
	else begin
		case(state)
			IDLE :begin
        key_flag <= 1'b0;
        if(key_in_nedge)begin
          state <= FILTER0;
          en_cnt <= 1'b1;
        end
        else
          state <= IDLE;
      end

			FILTER0:begin
				if(cnt_full)begin
					key_flag <= 1'b1;
					key_state <= 1'b0;
					en_cnt <= 1'b0;
					state <= DOWN;
				end
				else if(key_in_pedge)begin
					state <= IDLE;
					en_cnt <= 1'b0;
				end
				else
					state <= FILTER0;
			end

			DOWN:begin
					key_flag <= 1'b0;
					if(key_in_pedge)begin
						state <= FILTER1;
						en_cnt <= 1'b1;
					end
					else
						state <= DOWN;
      end

			FILTER1:begin
				if(cnt_full)begin
					key_flag <= 1'b1;
					key_state <= 1'b1;
					state <= IDLE;
					en_cnt <= 1'b0;
				end
				else if(key_in_nedge)begin
					en_cnt <= 1'b0;
					state <= DOWN;
				end
				else
					state <= FILTER1;
			end

			default:begin 
        state <= IDLE; 
        en_cnt <= 1'b0;		
        key_flag <= 1'b0;
        key_state <= 1'b1;
      end
				
		endcase	
	end
	
	always@(posedge clk50M or negedge reset_n)
	if(!reset_n)
		cnt <= 20'd0;
	else if(en_cnt)
		cnt <= cnt + 1'b1;
	else
		cnt <= 20'd0;
	
	always@(posedge clk50M or negedge reset_n)
	if(!reset_n)
		cnt_full <= 1'b0;
	else if(cnt == 20'd999_999)
		cnt_full <= 1'b1;
	else
		cnt_full <= 1'b0;	

endmodule
