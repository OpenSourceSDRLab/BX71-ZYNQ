//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2020/07/20 00:00:00
// Design Name: ram_ip
// Module Name: ctrl
// Project Name: ram_ip
// Target Devices: XC7A35T-2FGG484I
// Tool Versions: Vivado 2018.3
// Description: ram_ip Control program
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module ctrl(
	clk,
	reset_n,
	key_flag,
	key_state,
	rx_done,
	tx_done,
	addra,
	addrb,
	wea,
	send_en
);
	wire reset=~reset_n;
	input clk;     //Clock input 50M
	input reset_n;    //Module reset, active low
	input key_flag;   //Key flag
	input key_state;  //Key state
	input rx_done;    //One UART reception complete  
	input tx_done;    //One UART transmission complete
	output [7:0]addrb;      //dpram Read address
	output [7:0]addra;      //dpram Write address
	output wea;        //dpram Write enable
	output send_en;    //UART transmit enable
	
	reg [7:0]addrb;
	reg [7:0]addra;
	reg send_en;
	reg send_state;
	reg send_1st_en;
	reg tx_done_dly1;
	reg tx_done_dly2;
	reg tx_done_dly3;
	wire send_en_pre;

	assign wea = rx_done;

	always@(posedge clk or posedge reset)
	if(reset)
		addra <= 8'd0;
	else if(rx_done)
		addra <= addra + 1'b1;
	else
		addra <= addra;

  //Key controlled transmit state,
  //1 means data read from the dpram is sent over the UART
	always@(posedge clk or posedge reset)
	if(reset)
		send_state <= 1'b0;
	else if(key_flag && !key_state)
		send_state <= ~send_state;
	else
		send_state <= send_state;

	always@(posedge clk or posedge reset)
	if(reset)	
		addrb <= 8'd0;
	else if(tx_done && send_state == 1'b1)
		addrb <= addrb + 8'd1;
	else
		addrb <= addrb;

  //Switch to transmit state and enable sending the first word read
	always@(posedge clk or posedge reset)
	if(reset)	
		send_1st_en <= 1'b0;
	else if(key_flag && !key_state && send_state == 1'b0)
		send_1st_en <= 1'b1;
	else
		send_1st_en <= 1'b0;

	always@(posedge clk or posedge reset)
	if(reset)
	begin
		tx_done_dly1 <= 1'b0;
		tx_done_dly2 <= 1'b0;
		tx_done_dly3 <= 1'b0;
	end
	else
	begin
		tx_done_dly1 <= tx_done;
		tx_done_dly2 <= tx_done_dly1; 
		tx_done_dly3 <= tx_done_dly2;
	end

	assign send_en_pre = send_1st_en | (tx_done_dly3 && send_state == 1'b1);

	always@(posedge clk or posedge reset)
	if(reset)
		send_en <= 1'b0;
	else
		send_en <= send_en_pre;

endmodule