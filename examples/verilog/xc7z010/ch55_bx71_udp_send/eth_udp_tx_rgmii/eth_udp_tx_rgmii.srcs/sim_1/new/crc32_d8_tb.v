/////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2020/07/20 00:00:00
// Design Name: crc32_d8
// Module Name: crc32_d8_tb
// Project Name: crc32_d8
// Target Devices: XC7A35T-2FGG484I
// Tool Versions: Vivado 2018.3
// Description: crc32_d8 Module testbench testbech
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

`timescale 1ns/1ns
`define CLK_PERIOD 8

module crc32_d8_tb();
	reg           clk         ;
	reg           reset_n     ;
	reg    [7:0]  data        ;
	reg           crc_init    ;
	reg           crc_en      ;
	wire   [31:0] crc_result  ;

	initial clk = 1;
	always#(`CLK_PERIOD/2)clk = ~clk;

	initial begin
    reset_n = 1'b0;
    data = 8'd0;
    crc_init = 1'b0;
    crc_en = 1'b0;
    #(`CLK_PERIOD*20 + 1 );
    reset_n = 1'b1;
    #(`CLK_PERIOD*10); 
    
    crc_init = 1'b1;
    #(`CLK_PERIOD);
    crc_init = 1'b0;
    crc_en = 1'b1;
    repeat(30) begin
      data = data + 1;
      #(`CLK_PERIOD);
    end
    crc_en = 1'b0;

    #200;
    $stop;	
	end

	crc32_d8 crc32_d8
	(
		.clk         (clk         ),
		.reset_n     (reset_n     ),
		.data        (data        ),
		.crc_init    (crc_init    ),
		.crc_en      (crc_en      ),
		.crc_result  (crc_result  )
	);

endmodule
