module phy_reg_config(
	Clk,
	Rst_n,
	Phy_rst_n,
	Rd_Data,
	Phy_init_done,
	mdc,
	mdio
);
	input Clk;
	input Rst_n;
	output Phy_rst_n;
	output [15:0] Rd_Data;
	output Phy_init_done;
	output mdc;
	inout mdio;

	reg [21:0] reg_data;  //1 high bit (read/write) + 5-bit register address + 16-bit register data
	reg [21:0] mdio_data; //1 high bit (read/write) + 5-bit register address + 16-bit register data
	reg Go;					 //Transfer start trigger
	wire Trans_Done;      //Single transfer complete flag

	mdio_bit_shift mdio_bit_shift(
		.Clk        (Clk             ),
		.Rst_n      (Phy_rst_n       ),
		.Mode       (mdio_data[21]   ),
		.Go         (Go              ),
		.Phy_addr   (5'b00001        ),
		.Reg_addr   (mdio_data[20:16]),
		.Tx_Data    (mdio_data[15:0] ),
		.Rx_Data    (Rd_Data         ),
		.Trans_Done (Trans_Done      ),
		.mdc        (mdc             ),
		.mdio       (mdio            )
	);

	/*
	phy To reset, pull phy_rst_n low for at least 10ms, release it
	phy_rst_n, then wait at least another 30ms before accessing phy register
	*/
	wire start; //is 1, start configuring the PHY registers
	reg [24:0] cnt;
	always @ (posedge Clk or negedge Rst_n)
	begin
		if (!Rst_n)
			cnt <= 'd0;
		else if (cnt < 'd1_500_000)
			cnt <= cnt + 1'b1;
	end

	assign Phy_rst_n = (cnt > 'd500_000);
	assign start = (cnt > 'd1_500_000 - 1'b1);

	//PHY register configuration state control
	reg [1:0] state;
	reg [2:0] reg_cnt;
	parameter MAX_CNT = 2; //Number of registers to configure
	always @ (posedge Clk)
	begin
		if (!start) begin
			state <= 0;
			Go <= 1'b0;
			reg_cnt <= 'd0;
		end else if (reg_cnt < MAX_CNT) begin
			case (state)
				0: begin
						state <= 1;
						Go <= 1'b1;
						mdio_data <= reg_data;
					end
				1: begin
						if (Trans_Done) begin
							state <= 0;
							Go <= 1'b0;
							reg_cnt <= reg_cnt + 1'b1;
						end
					end
			endcase
		end
	end
	
	assign Phy_init_done = (reg_cnt == MAX_CNT);

	//Configure registers
	always @ (reg_cnt)
	begin
		case (reg_cnt)
		   0 : reg_data <= {1'b0, 5'd0, 16'h1200}; //PHY auto-negotiation
			1 : reg_data <= {1'b1, 5'd0, 16'h0000}; //Read
			default: reg_data <= {1'b0, 5'd0, 16'h1200};
		endcase
	end
	
endmodule
