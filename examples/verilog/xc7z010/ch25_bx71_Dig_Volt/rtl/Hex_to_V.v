/***************************************************
*	Module Name		:	Hex_to_V		   
*	Target Device	:	XC7Z020clg400-2
*	Tool versions	:	VIVADO 2018.3
*	Create Date		:	2021-09-20
*	Revision		   :	v1.0
*	Description		:  Convert the 12-bit ADC output to the actual voltage, and to
	*	               average 1024 samples into one value.
	                  This keeps the reading stable, as many voltmeters do
**************************************************/
module Hex_to_V(
			Clk,      //Module clock
			Rst_n,    //Module reset
			ADC_flag, //ADC Conversion complete flag
			Hex_data, //ADC Input binary number
			Voltage   //Actual voltage output
		);

	input Clk;
	input Rst_n;
	input ADC_flag;
	input [11:0]Hex_data;
	
	output [15:0]Voltage;
	
	reg [21:0]Hex_SUM;
	reg [11:0]Hex;
	
	//Count 1024 times
	reg [9:0]cnt;
	always@(posedge Clk or negedge Rst_n)
		if(!Rst_n)
			cnt <= 10'b0;
		else if(ADC_flag)
		   cnt <= cnt + 1'b1;
		else 
			cnt <= cnt;
	
   // Accumulate 1024 samples	
	always@(posedge Clk or negedge Rst_n)
		if(!Rst_n)
			Hex_SUM <= 22'd0;
		else if(cnt == 1023 && ADC_flag)
		   Hex_SUM <= 22'd0;
	   else if(ADC_flag)
		   Hex_SUM <= Hex_SUM + Hex_data;
	   else
		   Hex_SUM <= Hex_SUM;
	// Divide by 1024, take
	always@(posedge Clk or negedge Rst_n)
		if(!Rst_n)
			Hex <= 10'b0;
		else if(cnt == 1023 && ADC_flag)
		   Hex <= Hex_SUM[21:10];
    	else
		   Hex <= Hex;
//Voltage*1000 = (3.3*65536*Hex) >> 16
//Voltage*1000  = ((3.3/4096)*65536*1000*Hex) >> 16  52800

   assign Voltage = (52800 * Hex) >> 16;           
	

endmodule
