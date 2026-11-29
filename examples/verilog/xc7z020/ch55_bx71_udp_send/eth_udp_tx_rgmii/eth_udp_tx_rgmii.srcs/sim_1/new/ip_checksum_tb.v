/////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2019/05/01 00:00:00
// Design Name: 
// Module Name: ip_checksum_tb
// Project Name: 
// Target Devices: XC7A35T-2FGG484I
// Tool Versions: Vivado 2018.3
// Description: ip_checksum Module testbench testbech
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

module ip_checksum_tb();
	reg           clk            ;
	reg           reset_n        ;
  reg           cal_en         ;
  reg   [15:0]  IP_total_len   ;
  reg   [31:0]  src_ip         ;
  reg   [31:0]  dst_ip         ;
  wire  [15:0]  checksum       ;

	initial clk = 1;
	always#(`CLK_PERIOD/2)clk = ~clk;

  initial begin
    reset_n = 1'b0;
    cal_en = 1'b0;
    IP_total_len = 16'd0;
    src_ip = 32'hc0a80002;
    dst_ip = 32'hc0a80003;
    #(`CLK_PERIOD*20 + 1 );
    reset_n = 1'b1;
    #(`CLK_PERIOD*50);
    
    cal_en = 1'b1;
    IP_total_len = 16'h33;
    src_ip = 32'hc0a80002;
    dst_ip = 32'hc0a80003;
    #(`CLK_PERIOD)
    cal_en = 1'b0;
    
    #200;
    cal_en = 1'b1;
    IP_total_len = 16'h44;
    src_ip = 32'hc0a80004;
    dst_ip = 32'hc0a80005;
    #(`CLK_PERIOD)
    cal_en = 1'b0;

    #200;
    $stop;	
  end

  ip_checksum ip_checksum(
    .clk            (clk          ),
    .reset_n        (reset_n      ),
    .cal_en         (cal_en       ),
    .IP_ver         (4'h4         ),
    .IP_hdr_len     (4'h5         ),
    .IP_tos         (8'h00        ),
    .IP_total_len   (IP_total_len ),
    .IP_id          (16'h0000     ),
    .IP_rsv         (1'b0         ),
    .IP_df          (1'b0         ),
    .IP_mf          (1'b0         ),
    .IP_frag_offset (13'h0000     ),
    .IP_ttl         (8'h40        ),
    .IP_protocol    (8'h11        ),
    .src_ip         (src_ip       ),
    .dst_ip         (dst_ip       ),
    .checksum       (checksum     )
  );

endmodule
