`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2022/06/10 09:17:18
// Design Name: 
// Module Name: Digital_Tube_8Bits_Display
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


module Digital_Tube_8Bits_Display(
    input Clk,
    input Rst_n,
    input [7:0]En_Tube,//Display enable, one bit per digit, 1 = enabled
    input [7:0]Tube0,  //0 Value of 7-segment digit
    input [7:0]Tube1,  //1 Value of 7-segment digit
    input [7:0]Tube2,  //2 Value of 7-segment digit
    input [7:0]Tube3,  //3 Value of 7-segment digit
    input [7:0]Tube4,  //4 Value of 7-segment digit
    input [7:0]Tube5,  //5 Value of 7-segment digit
    input [7:0]Tube6,  //6 Value of 7-segment digit
    input [7:0]Tube7,  //7 Value of 7-segment digit
    output wire sh_cp,
    output wire st_cp,
    output wire ds
);
    parameter FREQ_DIVI_FAC = 8;
    parameter SHIFT_DIVI_FAC = 100000;  //Divider for the 7-segment refresh interval
    
    wire Shift_En;
    wire [7:0]Tube_Data;
    reg [15:0]Send_Data;
    
    reg [26:0]Shift_Cnt;
    reg [2:0]Tube_Sel;
    
    assign Shift_En = (Shift_Cnt == SHIFT_DIVI_FAC - 1);
    assign Tube_Data = (1 << Tube_Sel);
    //Divider counter for the digit refresh time
    always@(posedge Clk or negedge Rst_n)
    if(!Rst_n)
        Shift_Cnt <= 0;
    else if(Shift_Cnt >= SHIFT_DIVI_FAC - 1)
        Shift_Cnt <= 0;
    else
        Shift_Cnt <= Shift_Cnt + 1;
    
    //Loop over digits 0~7
    always@(posedge Clk or negedge Rst_n)
    if(!Rst_n)
        Tube_Sel <= 0;
    else if(Shift_En)  begin
        if(Tube_Sel >= 7)
            Tube_Sel <= 0;
        else
            Tube_Sel <= Tube_Sel + 1;
    end
    
    //Switch the digit select by digit number
    always@(Tube_Sel)begin
        case(Tube_Sel)
        3'd0:Send_Data = En_Tube[Tube_Sel] ? {Tube0, Tube_Data} : {8'hFF,Tube_Data};
        3'd1:Send_Data = En_Tube[Tube_Sel] ? {Tube1, Tube_Data} : {8'hFF,Tube_Data};
        3'd2:Send_Data = En_Tube[Tube_Sel] ? {Tube2, Tube_Data} : {8'hFF,Tube_Data};
        3'd3:Send_Data = En_Tube[Tube_Sel] ? {Tube3, Tube_Data} : {8'hFF,Tube_Data};
        3'd4:Send_Data = En_Tube[Tube_Sel] ? {Tube4, Tube_Data} : {8'hFF,Tube_Data};
        3'd5:Send_Data = En_Tube[Tube_Sel] ? {Tube5, Tube_Data} : {8'hFF,Tube_Data};
        3'd6:Send_Data = En_Tube[Tube_Sel] ? {Tube6, Tube_Data} : {8'hFF,Tube_Data};
        3'd7:Send_Data = En_Tube[Tube_Sel] ? {Tube7, Tube_Data} : {8'hFF,Tube_Data};
        endcase
    end

hc595_driver # (
    .FREQ_DIVI_FAC(FREQ_DIVI_FAC)
) hc595_driver (
	.clk(Clk),
	.reset_n(Rst_n),
	.data(Send_Data),
	.s_en(Shift_En),
	.sh_cp(sh_cp),
	.st_cp(st_cp),
	.ds(ds)
);

endmodule
