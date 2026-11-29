/***************************************************
*	Module Name		:	Channel_Slect		   
*	Target Device	:	XC7Z020clg400-2
*	Tool versions	:	VIVADO 2018.3
*	Create Date		:	2021-09-20
*	Revision		   :	v1.0
*	Description		:  Channel switch control
**************************************************/

module Channel_Slect(
			Clk,      //Module clock
			Rst_n,    //Module reset
			key_in,   //Key input
			ADC_CHSEL //Channel result output
		);

	input Clk;
	input Rst_n;
	input key_in;
	
	output reg [2:0] ADC_CHSEL;
	
	wire key_state;
	wire key_flag;
	
	key_filter key_filter(
		.Clk(Clk),
		.Rst_n(Rst_n),
		.key_in(key_in),
		.key_flag(key_flag),
		.key_state(key_state)
	);
	
	always@(posedge Clk or negedge Rst_n)
	if(!Rst_n)
		ADC_CHSEL <= 0;
	else if(key_flag && !key_state)begin
		if(ADC_CHSEL == 3'b111)
			ADC_CHSEL <= 3'd0;
		else
			ADC_CHSEL <= ADC_CHSEL + 1'b1;
	end
	else
		ADC_CHSEL <= ADC_CHSEL;




endmodule 