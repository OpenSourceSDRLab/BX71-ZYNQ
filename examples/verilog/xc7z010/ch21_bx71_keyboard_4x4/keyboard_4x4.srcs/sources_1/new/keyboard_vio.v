`timescale 1ns / 1ps

module keyboard_vio(
    clk,
    reset_n,
    keyboard_row_x4_i,
    keyboard_col_x4_o
    );
    
    input clk;
    input reset_n;
    input [3:0]keyboard_row_x4_i;
    output [3:0]keyboard_col_x4_o;
    
    wire key_flag;
    wire [3:0]key_value;
    
    keyboard_4x4 keyboard_4x4(
        .clk(clk),
        .reset_n(reset_n),
        .keyboard_row_x4_i(keyboard_row_x4_i),
        .keyboard_col_x4_o(keyboard_col_x4_o),
        .key_flag(key_flag),
        .key_value(key_value)
    );
    
    vio_0 vio_0 (
        .clk(clk),              // input wire clk
        .probe_in0(key_flag),  // input wire [0 : 0] probe_in0
        .probe_in1(key_value)  // input wire [3 : 0] probe_in1
    );
endmodule
