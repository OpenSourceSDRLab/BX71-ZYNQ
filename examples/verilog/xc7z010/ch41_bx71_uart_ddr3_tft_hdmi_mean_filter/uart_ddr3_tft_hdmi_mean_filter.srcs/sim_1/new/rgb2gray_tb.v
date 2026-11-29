`timescale 1ns / 1ps
`define CLK_PERIOD 20
//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2023/04/26 14:59:01
// Design Name: 
// Module Name: rgb2gray_tb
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


module rgb2gray_tb();
    reg clk;
    reg reset_p;
    reg rgb_valid;
    reg rgb_hs;
    reg rgb_vs;
    reg [7:0]red_8b_i;
    reg [7:0]green_8b_i;
    reg [7:0]blue_8b_i;
    
    wire [7:0]gray_8b_o;
    wire gray_valid;
    wire gray_hs;
    wire gray_vs;
    reg [7:0]comp1_gray;
    
    parameter PROC_METHOD = "LUT";//"AVERAGE":averaging, or FORMULA: direct formula, or LUT: look-up table
    
    rgb2gray
    #(
        .PROC_METHOD (PROC_METHOD) 
    )
    rgb2gray(
        .clk(clk),         //Clock
        .reset_p(reset_p),     //Reset
        .rgb_valid(rgb_valid),   //rgb Input valid flag
        .rgb_hs(rgb_hs),      //rgb Input line sync
        .rgb_vs(rgb_vs),      //rgb Input frame sync
        .red_8b_i(red_8b_i),    //R Input
        .green_8b_i(green_8b_i),  //G Input
        .blue_8b_i(blue_8b_i),   //B Input
        
        .gray_8b_o(gray_8b_o),   //GRAY Output
        .gray_valid(gray_valid),  //gray Output valid flag
        .gray_hs(gray_hs),     //gray Output line sync
        .gray_vs(gray_vs)      //gray Output frame sync
    );
    
    generate 
        if(PROC_METHOD == "AVERAGE") begin:PROC_AVERAGE
            always@(posedge clk)
            begin
                if(rgb_valid == 1'b1)
                    comp1_gray <= (red_8b_i + green_8b_i + blue_8b_i)/3;  
                else
                    comp1_gray <= 0;
            end
        end
        else if(PROC_METHOD == "FORMULA") begin:PROC_FORMULA
            always@(posedge clk)
            begin
                if(rgb_valid == 1'b1)
                  comp1_gray <= red_8b_i*0.299 + green_8b_i*0.587 + blue_8b_i*0.114;  
                else
                  comp1_gray <= 0;
            end
        end
    endgenerate

    initial clk = 1;
	always #10 clk = !clk;
	
    initial begin
        reset_p    = 1;
        rgb_valid  = 0;
        red_8b_i   = 0;
        green_8b_i = 0;
        blue_8b_i  = 0;   
        #(`CLK_PERIOD*200+1);
        reset_p    = 0;
        red_8b_i   = 56;
        green_8b_i = 124;
        blue_8b_i  = 203;
        #2000;
        
        rgb_valid = 1;
        repeat(256)begin
            #(`CLK_PERIOD)
            red_8b_i   = red_8b_i   + 1;
            green_8b_i = green_8b_i + 1;
            blue_8b_i  = blue_8b_i  + 1;
        end
        rgb_valid = 0;
        
        #2000;
        $stop;  
    end

endmodule
