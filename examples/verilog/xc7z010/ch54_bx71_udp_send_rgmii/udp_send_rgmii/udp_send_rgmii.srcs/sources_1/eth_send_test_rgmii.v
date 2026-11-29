/*
	RGMII ARP transmission on the interface
*/

module eth_send_test_rgmii(
	clk,
	rst_n,
	rgmii_gtx_clk,
	rgmii_tx_data,
	rgmii_tx_en,
	phy_rst_n
);
	input clk;
	input rst_n;
	
	output rgmii_gtx_clk;
	output [3:0]rgmii_tx_data;
	output rgmii_tx_en;
	
	wire gmii_tx_en;	//GMII Interface transmit data enable, active high
	wire gmii_tx_er;	//Transmit error, used to corrupt a packet
	wire [7:0]gmii_tx_data; //GMII Interface transmit data lines; the FPGA sends the data to the PHY chip over them
	
	output phy_rst_n;
	
	wire gmii_gtx_clk;
	
	pll pll(
		.clk_in1(clk),
		.clk_out1(gmii_gtx_clk)
	);
	
	eth_send_test eth_send_test(
		.rst_n(rst_n),
		.gmii_tx_clk(gmii_gtx_clk),
		.gmii_tx_en(gmii_tx_en),
		.gmii_tx_er(gmii_tx_er),
		.gmii_tx_data(gmii_tx_data),
		.phy_rst_n(phy_rst_n)
	);
	
	gmii_to_rgmii gmii_to_rgmii(
	    .reset_n(rst_n),
		.gmii_tx_clk(gmii_gtx_clk),
		.gmii_txd(gmii_tx_data),
		.gmii_txen(gmii_tx_en),
		.gmii_txer(),
		.rgmii_tx_clk(rgmii_gtx_clk),
		.rgmii_txd(rgmii_tx_data),
		.rgmii_txen(rgmii_tx_en)
	);

endmodule
