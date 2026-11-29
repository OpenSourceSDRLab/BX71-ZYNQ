`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2021/02/23 14:39:01
// Design Name: 
// Module Name: uart_cmd_rx
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

//This module checks whether the channel select (01, 10) was set initially; if not, counter data (00) is sent
module usb_cmd_rx(
    clk,
    reset,
    adc_ch_sel,
    set_sample_num,
    set_sample_speed,
    start_sample,
    cmdvalid,
    cmd_addr,
    cmd_data
        );
    input clk;
    input reset;
    input [31:0]cmd_data;
    input cmdvalid;
    input [7:0]cmd_addr;
    
    output reg [7:0]adc_ch_sel;
    output reg [31:0]set_sample_num;
    output reg start_sample;
    output reg [31:0]set_sample_speed;
        
      always@(posedge clk or posedge reset)
      if(reset)begin
        adc_ch_sel <= 8'b1111_1111;
        set_sample_num <= 31'd256;//Maximum sample count set to 4G
        start_sample <= 1'b0;
        set_sample_speed <= 32'd0;  
      end
      else if(cmdvalid)begin
        case(cmd_addr)
            0: start_sample <= 1'b1;
            1: adc_ch_sel <= cmd_data[7:0];
            2: set_sample_num <= cmd_data[31:0];
            3: set_sample_speed <= cmd_data[31:0];            
            4:
              begin
                adc_ch_sel <= cmd_data[7:0];
                set_sample_num <= cmd_data[23:8];
                start_sample <= 1'b1;
              end
          default:;
        endcase
      end
      else
        start_sample <= 1'b0;
endmodule
