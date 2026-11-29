
`timescale 1 ns / 1 ps

	module Digital_Tube_8Bits_v1_0 #
	(
		// Users to add parameters here
        parameter FREQ_DIVI_FAC = 8,        //TCK Divide
        parameter SHIFT_DIVI_FAC = 100000,  //Divider for the 7-segment refresh interval
		// User parameters ends
		// Do not modify the parameters beyond this line


		// Parameters of Axi Slave Bus Interface S00_AXI
		parameter integer C_S00_AXI_DATA_WIDTH	= 32,
		parameter integer C_S00_AXI_ADDR_WIDTH	= 4
	)
	(
		// Users to add ports here
        output sh_cp,
        output st_cp,
        output ds,
		// User ports ends
		// Do not modify the ports beyond this line


		// Ports of Axi Slave Bus Interface S00_AXI
		input wire  s00_axi_aclk,
		input wire  s00_axi_aresetn,
		input wire [C_S00_AXI_ADDR_WIDTH-1 : 0] s00_axi_awaddr,
		input wire [2 : 0] s00_axi_awprot,
		input wire  s00_axi_awvalid,
		output wire  s00_axi_awready,
		input wire [C_S00_AXI_DATA_WIDTH-1 : 0] s00_axi_wdata,
		input wire [(C_S00_AXI_DATA_WIDTH/8)-1 : 0] s00_axi_wstrb,
		input wire  s00_axi_wvalid,
		output wire  s00_axi_wready,
		output wire [1 : 0] s00_axi_bresp,
		output wire  s00_axi_bvalid,
		input wire  s00_axi_bready,
		input wire [C_S00_AXI_ADDR_WIDTH-1 : 0] s00_axi_araddr,
		input wire [2 : 0] s00_axi_arprot,
		input wire  s00_axi_arvalid,
		output wire  s00_axi_arready,
		output wire [C_S00_AXI_DATA_WIDTH-1 : 0] s00_axi_rdata,
		output wire [1 : 0] s00_axi_rresp,
		output wire  s00_axi_rvalid,
		input wire  s00_axi_rready
	);
	
	    wire [7:0]En_Tube;
        wire [7:0]Tube0;
        wire [7:0]Tube1;
        wire [7:0]Tube2;
        wire [7:0]Tube3;
        wire [7:0]Tube4;
        wire [7:0]Tube5;
        wire [7:0]Tube6;
        wire [7:0]Tube7;
                          
// Instantiation of Axi Bus Interface S00_AXI
	Digital_Tube_8Bits_v1_0_S00_AXI # ( 
		.C_S_AXI_DATA_WIDTH(C_S00_AXI_DATA_WIDTH),
		.C_S_AXI_ADDR_WIDTH(C_S00_AXI_ADDR_WIDTH)
	) Digital_Tube_8Bits_v1_0_S00_AXI_inst (
		.S_AXI_ACLK(s00_axi_aclk),
		.S_AXI_ARESETN(s00_axi_aresetn),
		.S_AXI_AWADDR(s00_axi_awaddr),
		.S_AXI_AWPROT(s00_axi_awprot),
		.S_AXI_AWVALID(s00_axi_awvalid),
		.S_AXI_AWREADY(s00_axi_awready),
		.S_AXI_WDATA(s00_axi_wdata),
		.S_AXI_WSTRB(s00_axi_wstrb),
		.S_AXI_WVALID(s00_axi_wvalid),
		.S_AXI_WREADY(s00_axi_wready),
		.S_AXI_BRESP(s00_axi_bresp),
		.S_AXI_BVALID(s00_axi_bvalid),
		.S_AXI_BREADY(s00_axi_bready),
		.S_AXI_ARADDR(s00_axi_araddr),
		.S_AXI_ARPROT(s00_axi_arprot),
		.S_AXI_ARVALID(s00_axi_arvalid),
		.S_AXI_ARREADY(s00_axi_arready),
		.S_AXI_RDATA(s00_axi_rdata),
		.S_AXI_RRESP(s00_axi_rresp),
		.S_AXI_RVALID(s00_axi_rvalid),
		.S_AXI_RREADY(s00_axi_rready),
		.En_Tube(En_Tube),
        .Tube0(Tube0),
        .Tube1(Tube1),
        .Tube2(Tube2),
        .Tube3(Tube3),
        .Tube4(Tube4),
        .Tube5(Tube5),
        .Tube6(Tube6),
        .Tube7(Tube7)
	);

	// Add user logic here
    Digital_Tube_8Bits_Display # (
        .FREQ_DIVI_FAC(FREQ_DIVI_FAC),
		.SHIFT_DIVI_FAC(SHIFT_DIVI_FAC)
	) Digital_Tube_8Bits_Display (
        .Clk(s00_axi_aclk),
        .Rst_n(s00_axi_aresetn),
        .En_Tube(En_Tube),
        .Tube0(Tube0),
        .Tube1(Tube1),
        .Tube2(Tube2),
        .Tube3(Tube3),
        .Tube4(Tube4),
        .Tube5(Tube5),
        .Tube6(Tube6),
        .Tube7(Tube7),
        .sh_cp(sh_cp),
        .st_cp(st_cp),
        .ds(ds)
    );
	// User logic ends

	endmodule
