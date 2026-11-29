//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2021/09/20 00:00:00
// Design Name: bin_counter
// Module Name: bin_counter
// Project Name: bin_counter
// Target Devices: xc7z020clg400-2
// Tool Versions: Vivado 2018.3
// Description: A counter blinks on-board led0 with a 1 second period; waveforms captured with ILA
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module bin_counter
(
	clk,
	reset_n,
	led
);
	input clk;
	input reset_n;
	output led;   
	reg led;
    wire reset;
    assign reset=~reset_n;
    parameter MCNT = 24_999_999;

	reg [24:0]cnt;	//Counter register

//Counter process	
always@(posedge clk or posedge reset)
if(reset)
	cnt <= 25'd0;
else if(cnt == MCNT)
	cnt <= 25'd0;
else
	cnt <= cnt + 1'b1;

    //led Output control process
    always@(posedge clk or posedge reset)
    if(reset)
        led <= 1'b1;
    else if(cnt == MCNT)
        led <= ~led;
    else
        led <= led;

    ila_0 ila_0 (
        .clk(clk), // input wire clk
    
        .probe0(cnt), // input wire [24:0]  probe0  
        .probe1(led)  // input wire [0:0]  probe1
    );

endmodule