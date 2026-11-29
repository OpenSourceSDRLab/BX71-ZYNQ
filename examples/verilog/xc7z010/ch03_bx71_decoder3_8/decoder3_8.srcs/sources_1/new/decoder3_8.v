//////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2021/09/20 00:00:00
// Design Name: decoder3_8
// Module Name: decoder3_8
// Project Name: decoder3_8
// Target Devices: xc7z020clg400-2
// Tool Versions: Vivado 2018.3
// Description: 3 8-way output decoder
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
module decoder3_8( 
		a,
		b,
		c,
		out
	);

	input a;//Input ports A
	input b;//Input ports B
	input c;//Input ports C
	
	output [7:0]out;//Output port
	reg [7:0]out;
	
	always@(a,b,c)
	begin
		case({a,b,c})
			3'b000:out = 8'b0000_0001;
			3'b001:out = 8'b0000_0010;
			3'b010:out = 8'b0000_0100;
			3'b011:out = 8'b0000_1000;
			3'b100:out = 8'b0001_0000;
			3'b101:out = 8'b0010_0000;
			3'b110:out = 8'b0100_0000;
			3'b111:out = 8'b1000_0000;
		endcase	
	end

endmodule
