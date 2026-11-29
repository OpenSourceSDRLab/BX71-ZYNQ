/////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2020/07/20 00:00:00
// Design Name: keyboard_4x4
// Module Name: keyboard_4x4
// Project Name: keyboard_4x4
// Target Devices: XC7A35T-2FGG484I
// Tool Versions: Vivado 2018.3
// Description: 4x4 Matrix keypad driver
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module keyboard_4x4(
	clk,
	reset_n,

	keyboard_row_x4_i,
	keyboard_col_x4_o,

	key_flag,
	key_value
);
	wire reset=~reset_n;
	input clk;
	input reset_n;
	input [3:0]keyboard_row_x4_i;
	
	output [3:0]keyboard_col_x4_o;
	output key_flag;
	output [3:0]key_value;
	
	reg [3:0]keyboard_col_x4_o;
	reg key_flag;
	reg [3:0]key_value;
	reg delay20ms_en;
	reg [19:0]delay20ms_cnt;
	reg delay20ms_flag;
	reg [10:0]state;
	reg [3:0]keyboard_row_reg;
	reg [3:0]keyboard_col_reg;
	reg [1:0]col_scan_cnt;
	reg [7:0]key_value_pre;
	reg key_flag_pre;

	localparam 
	WAIT_P = 8'b00000001,
	P_FILTER = 8'b00000010,
	READ_ROW_P = 8'b00000100,
	COL_SCAN = 8'b00001000,
	PRESS_RESULT = 8'b00010000,
	WAIT_R = 8'b00100000,
	R_FILTER = 8'b01000000,
	READ_ROW_R = 8'b10000000;

//Keys are debounced with a 20ms delay counter controlled by a delay enable
	always@(posedge clk or posedge reset)
	if(reset)
		delay20ms_cnt <= 20'd0;
	else if(delay20ms_en)
		delay20ms_cnt <= delay20ms_cnt + 1'b1;
	else
		delay20ms_cnt <= 20'd0;

	always@(posedge clk or posedge reset)
	if(reset)
		delay20ms_flag <= 1'b0;
	else if(delay20ms_cnt == 20'd999999)
		delay20ms_flag <= 1'b1;
	else
		delay20ms_flag <= 1'b0;

//State machine
	always@(posedge clk or posedge reset)
	if(reset)begin
		state <= WAIT_P;
		delay20ms_en <= 1'b0;
		keyboard_col_x4_o <= 4'b0000;
		keyboard_row_reg <= 4'b1111;
		keyboard_col_reg <= 4'b0000; 
		col_scan_cnt <= 2'd0;
		key_flag_pre <= 1'b0;
		key_value_pre <= 8'd0;
	end
	else begin
		case(state)
			WAIT_P: begin
				delay20ms_en <= 1'b0;
				keyboard_col_x4_o <= 4'b0000;
				keyboard_row_reg <= 4'b1111;
				keyboard_col_reg <= 4'b0000;
				col_scan_cnt <= 2'd0;        
				key_flag_pre <= 1'b0;
				key_value_pre <= 8'd0;
				if(keyboard_row_x4_i != 4'b1111)begin //A key press is detected: at least one row is low
					state <= P_FILTER;           //Enter the debounce state
					delay20ms_en <= 1'b1;               //Enable the 20ms delay
					end
				else begin
					state <= WAIT_P;			
					delay20ms_en <= 1'b0;
					end
				end
				
			P_FILTER:
				if(delay20ms_flag) begin  //20ms Delay expired; confirm again whether a key is pressed
					state <= READ_ROW_P;
					delay20ms_en <= 1'b0;
					end
				else begin
					state <= P_FILTER;				
					delay20ms_en <= 1'b1;   //20ms Delay not expired, keep counting
				end
			
			READ_ROW_P:
				if(keyboard_row_x4_i != 4'b1111)begin    //At least one row is low: a key is really pressed
					state <= COL_SCAN;	       //Enter the column scan state to find which key is pressed
					keyboard_row_reg  <= keyboard_row_x4_i;//Register the row signals
					keyboard_col_x4_o <= 4'b1110;
					end
				else begin                               //No row is 0: just bounce, no key pressed
					state <= WAIT_P;
				end
			
			COL_SCAN:        
				if(keyboard_row_x4_i == keyboard_row_reg) begin //Pressed key found
					state <= PRESS_RESULT;
					keyboard_col_reg <= keyboard_col_x4_o;
					end
				else if(col_scan_cnt == 2'd3) begin             //Scan finished without finding the key: treat as error and return to the initial state
					state <= WAIT_P;
					col_scan_cnt <= 2'd0;
					end
				else begin
					keyboard_col_x4_o <= {keyboard_col_x4_o[2:0],1'b1};
					col_scan_cnt <= col_scan_cnt + 1'b1;
					end

			PRESS_RESULT: begin //Record the confirmed key      
				state <= WAIT_R;
				keyboard_col_x4_o <= 4'b0000;
				key_flag_pre <= 1'b1;
				key_value_pre <= {keyboard_row_reg,keyboard_col_reg};
				end

			WAIT_R: begin                  //Wait for key release
				key_flag_pre <= 1'b0;
				if(keyboard_row_x4_i == 4'b1111)begin  //All rows high: release detected
					state <= R_FILTER;
					delay20ms_en <= 1'b1;
					end
				else begin
					state <= WAIT_R;
					delay20ms_en <= 1'b0;
					end
				end
			
			R_FILTER:					
				if(delay20ms_flag) begin     //20ms delay expired; confirm the release again
					state <= READ_ROW_R;
					delay20ms_en <= 1'b0;
				end
				else begin
					state <= R_FILTER;
					delay20ms_en <= 1'b1;
				end

			READ_ROW_R:
				if(keyboard_row_x4_i == 4'b1111)   //All rows high: release confirmed
					state <= WAIT_P;
				else                               //Not really released, just bounce
					state <= WAIT_R;
			default:state <= WAIT_P;
		endcase	
	end
	
	always@(posedge clk or posedge reset)
	if(reset)
		key_value <= 4'd0;
	else if(key_flag_pre)begin
		case(key_value_pre)  //{keyboard_row_reg,keyboard_col_reg}
			8'b1110_1110 : key_value <= 4'h0;
			8'b1110_1101 : key_value <= 4'h1;
			8'b1110_1011 : key_value <= 4'h2;
			8'b1110_0111 : key_value <= 4'h3;
			8'b1101_1110 : key_value <= 4'h4;
			8'b1101_1101 : key_value <= 4'h5;
			8'b1101_1011 : key_value <= 4'h6;
			8'b1101_0111 : key_value <= 4'h7;
			8'b1011_1110 : key_value <= 4'h8;
			8'b1011_1101 : key_value <= 4'h9;
			8'b1011_1011 : key_value <= 4'ha;
			8'b1011_0111 : key_value <= 4'hb;
			8'b0111_1110 : key_value <= 4'hc;
			8'b0111_1101 : key_value <= 4'hd;
			8'b0111_1011 : key_value <= 4'he;
			8'b0111_0111 : key_value <= 4'hf;
			default : key_value <= key_value;
		endcase
	end

	always@(posedge clk)
		key_flag <= key_flag_pre;
	
endmodule
