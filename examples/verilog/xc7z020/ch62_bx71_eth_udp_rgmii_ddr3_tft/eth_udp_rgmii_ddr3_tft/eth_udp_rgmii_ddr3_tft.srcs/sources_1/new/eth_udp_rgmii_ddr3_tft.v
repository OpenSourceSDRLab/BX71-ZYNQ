/////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date   : 2021/10/20 00:00:00
// Module Name   : eth_udp_gmii_ddr3_tft
// Description   : PC Download an image, PS DDR3 buffer, TFT display
// 
// Dependencies  : 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
/////////////////////////////////////////////////////////////////////////////////

module eth_udp_rgmii_ddr3_tft(
  //LED
  output          led              ,
  //Ethernet receive
   //eth_rx
  input           rgmii_rx_clk_i   ,
  input  [3:0]    rgmii_rxd        ,
  input           rgmii_rxdv       ,
  output          eth_reset_n,
  
  //TFT Interface
  output [15:0]   TFT_rgb          , //TFT Data output
  output          TFT_hs           , //TFT Horizontal sync signal
  output          TFT_vs           , //TFT Vertical sync signal
  output          TFT_clk          , //TFT Pixel clock
  output          TFT_de           , //TFT Data enable
  output          TFT_pwm          , //TFT Backlight control

  //DDR3 Interface
  // Inouts
  inout  [31:0]   ddr3_dq          ,
  inout  [3:0]    ddr3_dqs_n       ,
  inout  [3:0]    ddr3_dqs_p       ,
  // Outputs      
  output [14:0]   ddr3_addr        ,
  output [2:0]    ddr3_ba          ,
  output          ddr3_ras_n       ,
  output          ddr3_cas_n       ,
  output          ddr3_we_n        ,
  output          ddr3_reset_n     ,
  output [0:0]    ddr3_ck_p        ,
  output [0:0]    ddr3_ck_n        ,
  output [0:0]    ddr3_cke         ,
  output [0:0]    ddr3_cs_n        ,
  output [3:0]    ddr3_dm          ,
  output [0:0]    ddr3_odt         ,
  inout           FIXED_IO_ddr_vrn ,
  inout           FIXED_IO_ddr_vrp ,
  inout [53:0]    FIXED_IO_mio     ,
  inout           FIXED_IO_ps_clk  ,
  inout           FIXED_IO_ps_porb ,
  inout           FIXED_IO_ps_srstb
);
//PL DDR base address used here, leaving some space for the PS
parameter DDR_BASE_ADDR = 32'h1800000;

//*********************************
//Parameter
//*********************************
  localparam LOCAL_MAC  = 48'h00_0a_35_01_fe_c0;
  localparam LOCAL_IP   = 32'hc0_a8_00_02;
  localparam LOCAL_PORT = 16'd5000;

  localparam DISP_WIDTH  = 800;
  localparam DISP_HEIGHT = 480;
  
//*********************************
//Internal connect
//*********************************
  //clock
  wire          ps2pl_clk50m_0; //System clock input, 50MHz
  wire          ps2pl_resetn_0; //Reset input
  wire          pll_locked;
  wire          loc_clk33m;
  wire          loc_clk100m;
  wire          disp_clk;
  wire          disp_clk5x;
  wire          reset;
  wire          reset_pre;
  reg  [19:0]   reset_sync;
  //camera interface
  wire [15:0]   image_data;
  wire          image_data_valid;
  wire          image_data_hs;
  wire          image_data_vs;
  //tft
  wire          frame_begin;
  wire          disp_data_req;
  wire [15:0]   disp_data;
  wire          Frame_Begin;
  //VGA
  wire [4:0]Disp_Red;
  wire [5:0]Disp_Green;
  wire [4:0]Disp_Blue;
  //wr_fifo Interface
  wire          wrfifo_clk;
  wire          wrfifo_clr;
  wire [15:0]   wrfifo_din;
  wire          wrfifo_wren;
  //rd_fifo Interface
  wire          rdfifo_clk;
  wire          rdfifo_clr;
  wire          rdfifo_rden;
  wire [15 :0]  rdfifo_dout;
  //axi
  wire [3:0]    s_axi_awid;
  wire [31:0]   s_axi_awaddr;
  wire [7:0]    s_axi_awlen;
  wire [2:0]    s_axi_awsize;
  wire [1:0]    s_axi_awburst;
  wire [0:0]    s_axi_awlock;
  wire [3:0]    s_axi_awcache;
  wire [2:0]    s_axi_awprot;
  wire [3:0]    s_axi_awqos;
  wire [3:0]    s_axi_awregion;
  wire          s_axi_awvalid;
  wire          s_axi_awready;
  //
  wire [63:0]   s_axi_wdata;
  wire [7:0]    s_axi_wstrb;
  wire          s_axi_wlast;
  wire          s_axi_wvalid;
  wire          s_axi_wready;
  //
  wire [3:0]    s_axi_bid;
  wire [1:0]    s_axi_bresp;
  wire          s_axi_bvalid;
  wire          s_axi_bready;
  //
  wire [3:0]    s_axi_arid;
  wire [31:0]   s_axi_araddr;
  wire [7:0]    s_axi_arlen;
  wire [2:0]    s_axi_arsize;
  wire [1:0]    s_axi_arburst;
  wire [0:0]    s_axi_arlock;
  wire [3:0]    s_axi_arcache;
  wire [2:0]    s_axi_arprot;
  wire [3:0]    s_axi_arqos;
  wire [3:0]    s_axi_arregion;
  wire          s_axi_arvalid;
  wire          s_axi_arready;
  //
  wire [3:0]    s_axi_rid;
  wire [63:0]   s_axi_rdata;
  wire [1:0]    s_axi_rresp;
  wire          s_axi_rlast;
  wire          s_axi_rvalid;
  wire          s_axi_rready;
  //
  wire          s_axi_aclk;
  wire          s_axi_resetn;
  //
  wire [7:0]    uart_byte;
  wire          uart_byte_vaild;

  wire rgmii_rx_clk;
  wire gmii_rx_clk;
  wire [7:0] gmii_rxd;
  wire gmii_rxdv;
  wire eth_clk125m; 
  //eth Interface
  wire          eth_fifo_full;
  wire          eth_fifo_wr;
  wire [7 :0]   eth_fifo_din;
  wire          one_pkt_done;
  wire          pkt_error;
  wire [15:0]   rx_data;
  wire          rx_data_valid;
  wire          frame_dis_pulse;

  assign eth_reset_n         = 'b1;
  assign s_axi_aclk        = loc_clk100m;
  assign s_axi_resetn      = pll_locked;
  assign led               = pll_locked;
  
  assign reset             = ~ps2pl_resetn_0;
  
    mmcm mmcm
    (
    // Clock out ports
    .clk_out1(rgmii_rx_clk),     // output clk_out1
   // Clock in ports
    .clk_in1(rgmii_rx_clk_i));      // input clk_in1
    
   pll pll
   (
    // Clock out ports
    .clk_out1(loc_clk100m),     // output clk_out1
    .clk_out2(loc_clk33m),     // output clk_out2
    // Status and control signals
    .resetn(ps2pl_resetn_0), // input resetn
    .locked(pll_locked),       // output locked
   // Clock in ports
    .clk_in1(ps2pl_clk50m_0));      // input clk_in1
    
  //Ethernet receive
   rgmii_to_gmii rgmii_to_gmii(
        .reset(reset),
      
        .rgmii_rx_clk(rgmii_rx_clk),
        .rgmii_rxd(rgmii_rxd),
        .rgmii_rxdv(rgmii_rxdv),
      
        .gmii_rx_clk(gmii_rx_clk),
        .gmii_rxdv(gmii_rxdv),
        .gmii_rxd(gmii_rxd),
        .gmii_rxer( )
    );
  
    eth_udp_rx_gmii eth_udp_rx_gmii(
      .reset_p         (reset                ),
   
      .local_mac       (LOCAL_MAC             ),
      .local_ip        (LOCAL_IP              ),
      .local_port      (LOCAL_PORT            ),
   
      .clk125m_o       (eth_clk125m           ),
      .exter_mac       (                      ),
      .exter_ip        (                      ),
      .exter_port      (                      ),
      .rx_data_length  (                      ),
      .data_overflow_i (eth_fifo_full         ),
      .payload_valid_o (eth_fifo_wr           ),
      .payload_dat_o   (eth_fifo_din         ),
   
      .one_pkt_done    (one_pkt_done          ),
      .pkt_error       (pkt_error             ),
      .debug_crc_check (                      ),
   
      .gmii_rx_clk     (gmii_rx_clk           ),
      .gmii_rxdv       (gmii_rxdv             ),
      .gmii_rxd        (gmii_rxd              )
    );
    
  eth_rx_ctrl
  #(
    .O_DATA_WIDTH (16  )
  )eth_rx_ctrl
  (
    .clk          (eth_clk125m  ),
    .reset        (reset      ),

    .fifo_full    (eth_fifo_full),
    .fifo_wr      (eth_fifo_wr  ),
    .fifo_din     (eth_fifo_din ),

    .one_pkt_done (one_pkt_done ),
    .pkt_error    (pkt_error    ),

    .rx_data      (rx_data      ),
    .rx_data_valid(rx_data_valid)  
  );

    frame_check
  #(
    .IMAGE_WIDTH  ( DISP_WIDTH   ),
    .IMAGE_HEIGHT ( DISP_HEIGHT  ),
    .DATA_WIDTH   (      16      )
  )frame_check
  (
    .clk            (eth_clk125m      ),
    .reset          (reset          ),
    .data_i         ({rx_data[7:0],rx_data[15:8]} ),//Swap bytes: the host sends the low byte first, then the high byte
    .data_i_valid   (rx_data_valid    ),
    .data_o_valid   (image_data_valid ),
    .data_o         (image_data       ),
    .frame_dis_pulse(frame_dis_pulse  )
  );
  
    disp_driver disp_driver
  (
    .ClkDisp     (loc_clk33m     ),
    .Rst_p       (reset          ),

    .Data        (disp_data      ),
    .DataReq     (disp_data_req  ),

    .H_Addr      (               ),
    .V_Addr      (               ),

    .Disp_HS     (TFT_hs         ),
    .Disp_VS     (TFT_vs         ),
    .Disp_Red    (Disp_Red       ),
    .Disp_Green  (Disp_Green     ),
    .Disp_Blue   (Disp_Blue      ),
    .Frame_Begin (Frame_Begin    ),
    .Disp_DE     (TFT_de         ),
    .Disp_PCLK   (TFT_clk        )
  );
  assign TFT_rgb = {Disp_Red,Disp_Green,Disp_Blue};
  assign TFT_pwm = 1'b1;
  
  assign wrfifo_clr  = reset | frame_dis_pulse;
  assign wrfifo_clk  = eth_clk125m;
  assign wrfifo_din  = image_data;
  assign wrfifo_wren = image_data_valid;

  assign rdfifo_clr  = reset || frame_begin;
  assign rdfifo_clk  = loc_clk33m;
  assign rdfifo_rden = disp_data_req;
  assign disp_data   = rdfifo_dout;
  
  fifo_axi4_adapter #(
    .FIFO_DW                (16                   ),
    .WR_AXI_BYTE_ADDR_BEGIN (DDR_BASE_ADDR + 1'b1 ),
    .WR_AXI_BYTE_ADDR_END   (DDR_BASE_ADDR + DISP_WIDTH*DISP_HEIGHT*2),
    .RD_AXI_BYTE_ADDR_BEGIN (DDR_BASE_ADDR + 1'b1 ),
    .RD_AXI_BYTE_ADDR_END   (DDR_BASE_ADDR + DISP_WIDTH*DISP_HEIGHT*2),

    .AXI_DATA_WIDTH         (64                   ),
    .AXI_ADDR_WIDTH         (32                   ),
    .AXI_ID                 (4'b0000              ),
    .AXI_BURST_LEN          (8'd15                )  //axi burst length = 16
  )fifo_axi4_adapter_inst
  (
    //clock reset
    .clk                 (loc_clk100m         ),
    .reset               (~ps2pl_resetn_0     ),
    //wr_fifo Interface
    .wrfifo_clr          (wrfifo_clr          ),
    .wrfifo_clk          (wrfifo_clk         ),
    .wrfifo_wren         (wrfifo_wren         ),
    .wrfifo_din          (wrfifo_din          ),
    .wrfifo_full         (                    ),
    .wrfifo_wr_cnt       (                    ),
    //rd_fifo Interface
    .rdfifo_clr          (rdfifo_clr          ),
    .rdfifo_clk          (rdfifo_clk          ),
    .rdfifo_rden         (rdfifo_rden         ),
    .rdfifo_dout         (rdfifo_dout         ),
    .rdfifo_empty        (                    ),
    .rdfifo_rd_cnt       (                    ),
    // Master Interface Write Address Ports
    .m_axi_awid          (s_axi_awid          ),
    .m_axi_awaddr        (s_axi_awaddr        ),
    .m_axi_awlen         (s_axi_awlen         ),
    .m_axi_awsize        (s_axi_awsize        ),
    .m_axi_awburst       (s_axi_awburst       ),
    .m_axi_awlock        (s_axi_awlock        ),
    .m_axi_awcache       (s_axi_awcache       ),
    .m_axi_awprot        (s_axi_awprot        ),
    .m_axi_awqos         (s_axi_awqos         ),
    .m_axi_awregion      (s_axi_awregion      ),
    .m_axi_awvalid       (s_axi_awvalid       ),
    .m_axi_awready       (s_axi_awready       ),
    // Master Interface Write Data Ports
    .m_axi_wdata         (s_axi_wdata         ),
    .m_axi_wstrb         (s_axi_wstrb         ),
    .m_axi_wlast         (s_axi_wlast         ),
    .m_axi_wvalid        (s_axi_wvalid        ),
    .m_axi_wready        (s_axi_wready        ),
    // Master Interface Write Response Ports
    .m_axi_bid           (4'b0000             ),
    .m_axi_bresp         (s_axi_bresp         ),
    .m_axi_bvalid        (s_axi_bvalid        ),
    .m_axi_bready        (s_axi_bready        ),
    // Master Interface Read Address Ports
    .m_axi_arid          (s_axi_arid          ),
    .m_axi_araddr        (s_axi_araddr        ),
    .m_axi_arlen         (s_axi_arlen         ),
    .m_axi_arsize        (s_axi_arsize        ),
    .m_axi_arburst       (s_axi_arburst       ),
    .m_axi_arlock        (s_axi_arlock        ),
    .m_axi_arcache       (s_axi_arcache       ),
    .m_axi_arprot        (s_axi_arprot        ),
    .m_axi_arqos         (s_axi_arqos         ),
    .m_axi_arregion      (s_axi_arregion      ),
    .m_axi_arvalid       (s_axi_arvalid       ),
    .m_axi_arready       (s_axi_arready       ),
    // Master Interface Read Data Ports
    .m_axi_rid           (4'b0000             ),
    .m_axi_rdata         (s_axi_rdata         ),
    .m_axi_rresp         (s_axi_rresp         ),
    .m_axi_rlast         (s_axi_rlast         ),
    .m_axi_rvalid        (s_axi_rvalid        ),
    .m_axi_rready        (s_axi_rready        )
  );


  system_wrapper system_wrapper
  (
    .DDR_addr            (ddr3_addr           ),
    .DDR_ba              (ddr3_ba             ),
    .DDR_cas_n           (ddr3_cas_n          ),
    .DDR_ck_n            (ddr3_ck_n           ),
    .DDR_ck_p            (ddr3_ck_p           ),
    .DDR_cke             (ddr3_cke            ),

    .DDR_cs_n            (ddr3_cs_n           ),
    .DDR_dm              (ddr3_dm             ),
    .DDR_dq              (ddr3_dq             ),
    .DDR_dqs_n           (ddr3_dqs_n          ),
    .DDR_dqs_p           (ddr3_dqs_p          ),
    .DDR_odt             (ddr3_odt            ),
    .DDR_ras_n           (ddr3_ras_n          ),
    .DDR_reset_n         (ddr3_reset_n        ),
    .DDR_we_n            (ddr3_we_n           ),
    .FIXED_IO_ddr_vrn    (FIXED_IO_ddr_vrn    ),
    .FIXED_IO_ddr_vrp    (FIXED_IO_ddr_vrp    ),
    .FIXED_IO_mio        (FIXED_IO_mio        ),
    .FIXED_IO_ps_clk     (FIXED_IO_ps_clk     ),
    .FIXED_IO_ps_porb    (FIXED_IO_ps_porb    ),
    .FIXED_IO_ps_srstb   (FIXED_IO_ps_srstb   ),
    .ps2pl_clk50m_0      (ps2pl_clk50m_0      ),
    .ps2pl_resetn_0      (ps2pl_resetn_0      ),
    //Slave Interface Read Address Ports
    .pl2ps_axi_0_araddr  (s_axi_araddr        ),
    .pl2ps_axi_0_arburst (s_axi_arburst       ),
    .pl2ps_axi_0_arcache (s_axi_arcache       ),
    .pl2ps_axi_0_arlen   (s_axi_arlen         ),
    .pl2ps_axi_0_arlock  (s_axi_arlock        ),
    .pl2ps_axi_0_arprot  (s_axi_arprot        ),
    .pl2ps_axi_0_arqos   (s_axi_arqos         ),
//    .pl2ps_axi_0_arregion(s_axi_arregion      ),
    .pl2ps_axi_0_arready (s_axi_arready       ),
    .pl2ps_axi_0_arsize  (s_axi_arsize        ),
    .pl2ps_axi_0_arvalid (s_axi_arvalid       ),
    //Slave Interface Write Address Ports
    .pl2ps_axi_0_awaddr  (s_axi_awaddr        ),
    .pl2ps_axi_0_awburst (s_axi_awburst       ),
    .pl2ps_axi_0_awcache (s_axi_awcache       ),
    .pl2ps_axi_0_awlen   (s_axi_awlen         ),
    .pl2ps_axi_0_awlock  (s_axi_awlock        ),
    .pl2ps_axi_0_awprot  (s_axi_awprot        ),
    .pl2ps_axi_0_awqos   (s_axi_awqos         ),
//    .pl2ps_axi_0_awregion(s_axi_awregion      ),
    .pl2ps_axi_0_awready (s_axi_awready       ),
    .pl2ps_axi_0_awsize  (s_axi_awsize        ),
    .pl2ps_axi_0_awvalid (s_axi_awvalid       ),
    //Slave Interface Write Response Ports
    .pl2ps_axi_0_bready  (s_axi_bready        ),
    .pl2ps_axi_0_bresp   (s_axi_bresp         ),
    .pl2ps_axi_0_bvalid  (s_axi_bvalid        ),
    //Slave Interface Read Data Ports
    .pl2ps_axi_0_rdata   (s_axi_rdata         ),
    .pl2ps_axi_0_rlast   (s_axi_rlast         ),
    .pl2ps_axi_0_rready  (s_axi_rready        ),
    .pl2ps_axi_0_rresp   (s_axi_rresp         ),
    .pl2ps_axi_0_rvalid  (s_axi_rvalid        ),
    //Slave Interface Write Data Ports
    .pl2ps_axi_0_wdata   (s_axi_wdata         ),
    .pl2ps_axi_0_wlast   (s_axi_wlast         ),
    .pl2ps_axi_0_wready  (s_axi_wready        ),
    .pl2ps_axi_0_wstrb   (s_axi_wstrb         ),
    .pl2ps_axi_0_wvalid  (s_axi_wvalid        ),
    //Slave Interface ACLK RESET
    .pl2ps_axi_aclk_0    (s_axi_aclk          ),
    .pl2ps_axi_resetn_0  (s_axi_resetn        )
  );

endmodule