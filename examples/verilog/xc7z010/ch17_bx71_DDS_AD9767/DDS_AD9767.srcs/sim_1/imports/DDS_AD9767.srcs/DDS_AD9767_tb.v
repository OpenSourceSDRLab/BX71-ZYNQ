`timescale 1ns / 1ps

module DDS_AD9767_tb;
    
    reg Clk;
    reg  Reset_n;
    wire  [13:0]DataA;
	wire  [13:0]DataB;
	wire  ClkA;
	wire  WRTA;
	wire  ClkB;
	wire  WRTB;
	
    		   
    DDS_AD9767    DDS_AD9767(
        .Clk(Clk),
        .Reset_n(Reset_n),
        .DataA(DataA),
        .ClkA(ClkA),
        .WRTA(WRTA),
        .DataB(DataB),
        .WRTB(WRTB),
        .ClkB(ClkB)
    );  

    initial Clk = 1;
    always #10 Clk = ~Clk;
		   
    initial begin
        Reset_n = 0;
        #201;
        Reset_n = 1;
        #2000000;
        $stop;    
    end  
endmodule
