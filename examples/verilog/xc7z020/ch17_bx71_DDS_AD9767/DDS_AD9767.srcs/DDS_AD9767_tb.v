`timescale 1ns / 1ps

module DDS_AD9767_tb;
    
    reg Clk;
    reg  Reset_n;
    reg  press_key;
    reg  [3:0]press_key_value;
    wire  [3:0]keyboard_row_x4_i;
    wire  [2:0]keyboard_col_x3_o;
    wire  [13:0]DataA;
	wire  [13:0]DataB;
	wire  ClkA;
	wire  WRTA;
	wire  ClkB;
	wire  WRTB;
	
    		   
    DDS_AD9767 DDS_AD9767(
        .Clk(Clk),
        .Reset_n(Reset_n),
        .DataA(DataA),
        .ClkA(ClkA),
        .WRTA(WRTA),
        .DataB(DataB),
        .WRTB(WRTB),
        .ClkB(ClkB),
    );  

    initial Clk = 1;
    always #10 Clk = ~Clk;
		   
    initial begin
        Reset_n = 0;
        press_key <= 0;
		#201;
        Reset_n = 1;
        #201;
        #1000;
		
        press_key <= 1;
        press_key_value <= 4'h0;
        #20;
        press_key <= 0;
        #230000;

        press_key <= 1;
        press_key_value <= 4'h0;
        #20;
        press_key <= 0;
        #230000;
        
        press_key <= 1;
        press_key_value <= 4'h1;
        #20;
        press_key <= 0;
        #230000; 
        
        press_key <= 1;
        press_key_value <= 4'h1;
        #20;
        press_key <= 0;
        #230000;
        
        press_key <= 1;
        press_key_value <= 4'h5;
        #20;
        press_key <= 0;
        #230000;        

        press_key <= 1;
        press_key_value <= 4'h6;
        #20;
        press_key <= 0;
        #230000;
        
        press_key <= 1;
        press_key_value <= 4'h6;
        #20;
        press_key <= 0;
        #1000;                
        #1000000;
        $stop;    
    end
    
    
endmodule
