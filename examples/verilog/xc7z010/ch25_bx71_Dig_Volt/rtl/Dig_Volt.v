/***************************************************
*	Module Name		:	Dig_Volt		   
*	Target Device	:	XC7Z020clg400-2
*	Tool versions	:	VIVADO 2018.3
*	Create Date		:	2021-09-20
*	Revision		   :	v1.1, change the 7-segment data format (line 110)
*	Description		:  8-channel digital voltmeter top-level file
**************************************************/

module Dig_Volt(
			Clk,	
			Rst_n,
			key_in,
			
			ADC_SCLK,
			ADC_CS_N,
			ADC_DOUT,
			ADC_DIN,

			
			SH_CP,
			ST_CP,
			DS
	);

	input Clk;	//Input clock
	input Rst_n; //Reset input, active low
	input key_in; //Channel switch	
	
	output  ADC_SCLK;	//ADC Serial data interface clock
	output  ADC_CS_N;  //ADC Serial data interface enable
	input   ADC_DOUT;		//ADC Conversion result, from the ADC to FPGA
	output  ADC_DIN;	//ADC Control output: the FPGA sends the channel control word to ADC
   //input En_Conv;	//Single-conversion enable: a one-cycle high pulse starts one conversion
	//output ADC_State;	//ADC Status: low while the ADC converts, high when idle	
	
	output SH_CP;	//shift clock
	output ST_CP;	//latch data clock
	output DS;	//shift serial data
	
	
	wire [2:0] ADC_CHSEL;
	wire Conv_Done;
   wire [11:0] Data;	//ADC Conversion result	
	wire [15:0] Voltage;
	wire [15:0] Voltage_BCD;
	wire [31:0] disp_data;
	
	Channel_Slect Channel_Slect(
		.Clk(Clk),
		.Rst_n(Rst_n),
		.key_in(key_in),
		.ADC_CHSEL(ADC_CHSEL)
	);	
	/*
	ISSP_CHSEL ISSP_CHSEL(
		.probe(ADC_CHSEL)
		);
	*/

	adc128s102 adc128s102(
		.Clk(Clk),
		.Rst_n(Rst_n),
		.Channel(ADC_CHSEL),
		.Data(Data),
		.En_Conv(1'b1),
		.Conv_Done(Conv_Done),
		.ADC_State(),
		.DIV_PARAM(8'd13),
		.ADC_SCLK(ADC_SCLK),
		.ADC_DOUT(ADC_DOUT),
		.ADC_DIN(ADC_DIN),
		.ADC_CS_N(ADC_CS_N)
	);
	/*
	ISSP_ADC ISSP_ADC(
		.probe(Data)
		);
		*/
   //Convert the 10-bit ADC output to the actual voltage
	Hex_to_V Hex_to_V(
			.Clk(Clk),
			.Rst_n(Rst_n),
			.ADC_flag(Conv_Done),
			.Hex_data(Data),
			.Voltage(Voltage)
			);
	/*	
	ISSP_V ISSP_V(
		.probe(Voltage)
		);	
	*/
	//Convert the voltage to BCD
	Binary_to_BCD Binary_to_BCD(
		.Clk(Clk),
		.Rst_n(Rst_n),
		.Do_Translate(1'b1),
		.Bin(Voltage),
		.Bcd(Voltage_BCD),
		.Done_Sig()
	);
	/*
	ISSP_HEX ISSP_HEX(
		.probe(disp_data)
		);
		*/
		
	/*Code d is the segment pattern of H and code e is blank; see lines 86 and 87 of the HEX8 file*/
	assign disp_data = {4'hC,4'hd,{1'b0,ADC_CHSEL},4'he,Voltage_BCD};

	HEX_top HEX_top(
		.Clk(Clk),
		.Rst_n(Rst_n),
		.disp_data(disp_data),//Voltage_BCD 
		.SH_CP(SH_CP),
		.ST_CP(ST_CP),
		.DS(DS)
	);


endmodule 