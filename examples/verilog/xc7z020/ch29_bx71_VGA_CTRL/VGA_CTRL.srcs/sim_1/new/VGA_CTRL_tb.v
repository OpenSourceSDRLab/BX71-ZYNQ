`timescale 1ns/1ns

`define clk_period 40

module VGA_CTRL_tb;
    //----------------Module inputs----------------
    reg  Clk25M;          //System input clock 25MHZ
    reg  Rst_n;
    reg  [23:0]data_in;     //Data to display

    //----------------Module outputs----------------
    wire [9:0]hcount;
    wire [9:0]vcount;
    wire [23:0]VGA_RGB;  //VGA Data output
    wire VGA_HS;           //VGA Horizontal sync signal
    wire VGA_VS;           //VGA Vertical sync signal
    wire VGA_BLK;           //VGA Horizontal sync signal
    wire VGA_CLK;           //VGA Vertical sync signal
    
    reg [11:0]V_cnt = 0;//Scan line counter
    
    VGA_CTRL VGA_CTRL(
        .Clk25M(Clk25M),    //System input clock 25MHZ
        .Rst_n(Rst_n),
        .data_in(data_in),  //Data to display
        .hcount(hcount),        //VGA Horizontal scan counter
        .vcount(vcount),        //VGA Vertical scan counter
        .VGA_RGB(VGA_RGB),  //VGA Data output
        .VGA_HS(VGA_HS),        //VGA Horizontal sync signal
        .VGA_VS(VGA_VS),        //VGA Vertical sync signal
        .VGA_BLK(VGA_BLK),      //VGA Vertical blanking signal
        .VGA_CLK(VGA_CLK)   //VGA DAC Output clock
    );

    initial Clk25M = 0;
    always #(`clk_period/2) Clk25M = ~Clk25M;
    
    initial begin
        Rst_n = 0;
        data_in = 8'd0;
        #(`clk_period *20 +1);
        Rst_n = 1;
        data_in = 24'hffffff;
    end
    
    initial begin
        wait(V_cnt == 3);//End the simulation after 2 frames
        $stop;
    end
    
    always @(posedge VGA_VS)//Count the scanned frames
        V_cnt <= V_cnt + 1'b1;
    
endmodule
