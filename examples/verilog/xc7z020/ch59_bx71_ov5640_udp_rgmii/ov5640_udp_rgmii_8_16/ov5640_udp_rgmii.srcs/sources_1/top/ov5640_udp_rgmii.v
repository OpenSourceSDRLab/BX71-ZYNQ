/////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date   : 2019/05/01 00:00:00
// Module Name   : ov5640_udp_gmii
// Description   : Camera capture, sent over Ethernet UDP
// 
// Dependencies  : 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
/////////////////////////////////////////////////////////////////////////////////

module ov5640_udp_rgmii(
  //System clock reset
  input       clk50m        , //System clock input, 50MHz
  input       reset_n       , //Reset input
 // eth interface
  output 			rgmii_gtxc,
  output [3:0]      rgmii_txd,
  output 			rgmii_txen,
  output 			eth_mdc,
  inout 			eth_mdio,
  output 			eth_rst_n,
	
  //camera interface
  output      camera_sclk   ,
  inout       camera_sdat   ,
  input       camera_vsync  ,
  input       camera_href   ,
  input       camera_pclk   ,
  output      camera_xclk   ,
  input  [7:0]camera_data   ,
  
  output      camera_rst_n  ,
  //led
  output      led         
);
  //*****************************
  //Set IMAGE Size  
  parameter IMAGE_WIDTH  = 1280;
  parameter IMAGE_HEIGHT = 720;
  //Set ETH 
  parameter DST_MAC   = 48'hFF_FF_FF_FF_FF_FF;
  parameter SRC_MAC   = 48'h00_0a_35_01_fe_c0;
  parameter DST_IP    = 32'hc0_a8_00_03;
  parameter SRC_IP    = 32'hc0_a8_00_02;
  parameter DST_PORT  = 16'd6102;
  parameter SRC_PORT  = 16'd5000;
  //*****************************
  //clock
  wire          pll_locked;
  wire          loc_clk50m;
  wire          loc_clk125m;
  wire          loc_clk24m;
  //reset
  wire          g_rst_p;
  //camera interface
  wire          camera_init_done;
  wire          pclk_bufg_o;
  wire [15:0]   image_data;
  wire          image_data_valid;
  wire          image_data_hs;
  wire          image_data_vs;
  wire [11:0]   image_data_xaddr;
  wire [11:0]   image_data_yaddr;

  reg           pixel_data_valid;
  reg  [15:0]   pixel_data;

  wire          tx_en_pulse;
  wire          tx_done;
  wire          fifo_rd;
  wire [7:0]    fifo_dout;

  assign g_rst_p     = ~pll_locked;
  assign led         = camera_init_done;

  pll pll
  (
    // Clock out ports
    .clk_out1 (loc_clk50m  ), // output clk_out1
    .clk_out2 (loc_clk125m ), // output clk_out2
    .clk_out3 (loc_clk24m  ), // output clk_out3
    // Status and control signals
    .resetn   (reset_n     ), // input reset
    .locked   (pll_locked  ), // output locked
    // Clock in ports
    .clk_in1  (clk50m      )  // input clk_in1
  );

	wire phy_init;
	phy_reg_config 
	#(
	.speed(2'b10)//2'b10 gigabit, 2'b01 100M, 2'b00 10M
	)phy_reg_config_inst(
		.clk(loc_clk50m),
		.rst_n(~g_rst_p),
		.phy_rst_n(eth_rst_n),		
		.mdc(eth_mdc),
		.mdio(eth_mdio),
		.phy_init_done(phy_init)
	);

  assign camera_xclk = loc_clk24m;

  camera_init
  #(
    .CAMERA_TYPE  ( "ov5640"            ),//"ov5640" or "ov7725"
    .IMAGE_TYPE     ( 0            ),// 0: RGB; 1: JPEG
    .IMAGE_WIDTH ( IMAGE_WIDTH  ),// Image width
    .IMAGE_HEIGHT( IMAGE_HEIGHT ),// Image height
    .IMAGE_FLIP_EN  ( 0            ),// 0: No flip, 1: flip vertically
    .IMAGE_MIRROR_EN( 0            ) // 0: No mirror, 1: mirror horizontally
  )camera_init
  (
    .Clk         (loc_clk50m       ),
    .Rst_n       (~g_rst_p          ),
    .Init_Done   (camera_init_done ),
    .camera_rst_n(camera_rst_n     ),
    .camera_pwdn (                 ),
    .i2c_sclk    (camera_sclk      ),
    .i2c_sdat    (camera_sdat      )
  );

  BUFG BUFG_inst (
    .O(pclk_bufg_o ), // 1-bit output: Clock output
    .I(camera_pclk )  // 1-bit input: Clock input
  );

  DVP_Capture DVP_Capture(
    .Rst_p      (g_rst_p          ),//input
    .PCLK       (pclk_bufg_o      ),//input
    .Vsync      (camera_vsync     ),//input
    .Href       (camera_href      ),//input
    .Data       (camera_data      ),//input     [7:0]

    .ImageState (                 ),//output reg
    .DataValid  (image_data_valid ),//output
    .DataPixel  (image_data       ),//output    [15:0]
    .DataHs     (image_data_hs    ),//output
    .DataVs     (image_data_vs    ),//output
    .Xaddr      (image_data_xaddr ),//output    [11:0]
    .Yaddr      (image_data_yaddr ) //output    [11:0]
  );

//-------------------------------------------
  //Add a line number to each camera line, 2byte
  reg        image_data_hs_dly1;
  reg [15:0] image_data_dly1;
  reg        image_data_valid_dly1;

  always@(posedge pclk_bufg_o)
  begin
    image_data_hs_dly1    <= image_data_hs;
    //image_data_dly1       <= image_data_xaddr; //use to sim
    image_data_dly1       <= image_data;
    image_data_valid_dly1 <= image_data_valid;
  end

  always@(posedge pclk_bufg_o or posedge g_rst_p)
  if(g_rst_p)
    pixel_data <= 0;
  else if(~image_data_hs_dly1 && image_data_hs)
    pixel_data <= image_data_yaddr - 1'b1;    //add_row_num
  else if(image_data_valid_dly1)
    pixel_data <= image_data_dly1;

  always@(posedge pclk_bufg_o or posedge g_rst_p)
  if(g_rst_p)
    pixel_data_valid <= 0;
  else if(~image_data_hs_dly1 && image_data_hs)
    pixel_data_valid <= 1;
  else if(image_data_valid_dly1)
    pixel_data_valid <= 1;
  else
    pixel_data_valid <= 0;
//-------------------------------------------

  eth_tx_ctrl
  #(
    .PAYLOAD_DATA_BYTE (2              ),
    .PAYLOAD_LENGTH    (IMAGE_WIDTH +1 )
  )eth_tx_ctrl_inst
  (
    .reset_p          (g_rst_p          ),

    .clk              (pclk_bufg_o      ),
    .data_i           ({pixel_data[7:0],pixel_data[15:8]}),
    .data_valid_i     (pixel_data_valid),

    .eth_txfifo_rd_clk(loc_clk125m      ),
    .tx_en_pulse      (tx_en_pulse      ),
    .tx_done          (tx_done          ),
    .eth_txfifo_rden  (fifo_rd          ),
    .eth_txfifo_dout  (fifo_dout        )
  );
  
  wire[7:0] gmii_txd;
  wire gmii_tx_clk;
  wire gmii_txen;
  

  //eth udp 1g
  eth_udp_tx_gmii eth_udp_tx_gmii(
    .clk125m      (loc_clk125m           ),
    .reset_p      (g_rst_p               ),

    .tx_en_pulse  (tx_en_pulse           ),
    .tx_done      (tx_done               ),
    
    .dst_mac      (DST_MAC               ),
    .src_mac      (SRC_MAC               ),
    .dst_ip       (DST_IP                ),
    .src_ip       (SRC_IP                ),
    .dst_port     (DST_PORT              ),
    .src_port     (SRC_PORT              ),
    
    .data_length  (IMAGE_WIDTH*2+2       ),
    
    .payload_req_o(fifo_rd               ),
    .payload_dat_i(fifo_dout             ),

    .gmii_tx_clk  (gmii_tx_clk           ),
    .gmii_txen    (gmii_txen             ),
    .gmii_txd     (gmii_txd              )
  );
  
   gmii_to_rgmii gmii_to_rgmii(
  .reset_n(reset_n),

  .gmii_tx_clk(gmii_tx_clk),
  .gmii_txd(gmii_txd),
  .gmii_txen(gmii_txen),
  .gmii_txer(1'b0),

  .rgmii_tx_clk(rgmii_gtxc),
  .rgmii_txd(rgmii_txd),
  .rgmii_txen(rgmii_txen)
);

endmodule