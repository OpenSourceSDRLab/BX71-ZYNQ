/////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date   : 2021/10/20 00:00:00
// Module Name   : acm7606_ddr3_usb
// Description   : USB Data acquisition experiment, PS DDR3 buffer
// 
// Dependencies  : 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
/////////////////////////////////////////////////////////////////////////////////
//`define USE_TEST_DATA

module acm7606_ddr3_usb(
  //AD7606
  output wire         ad7606_cs_n_o,         
  output wire         ad7606_rd_n_o,         
  input  wire         ad7606_busy_i,         
  input  wire [15:0]  ad7606_db_i,           
  output wire [2:0]   ad7606_os_o,           
  output wire         ad7606_reset_o,        
  output wire         ad7606_convst_o, 
  //USB
  output 		 fx2_clear		   , 
  inout [15:0]   fx2_fdata		   ,
  input          fx2_flagb         ,
  input 		 fx2_flagc         ,
  input 		 fx2_ifclk         ,
    
  output [1:0]   fx2_faddr         ,
  output         fx2_sloe		   ,
  output 		 fx2_slwr          ,
  output         fx2_slrd          ,
  output         fx2_pkt_end       , 
  output         fx2_slcs          ,
  //LED
  output          led              ,
  input           reset_n          ,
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
parameter DDR_BASE_ADDR = 32'h18000000;

//*********************************
//Internal connect
//*********************************
  //clock
  wire          ps2pl_clk50m_0; //System clock input, 50MHz
  wire          ps2pl_resetn_0; //Reset input
  wire          pll_locked;
  wire          loc_clk100m;
  wire          reset;
  wire          reset_pre;
  reg  [19:0]   reset_sync;
  //USB
  wire          rw_switch;
  wire          inout_switch; //0: read Command from the PC to the FPGA   1: write, the FPGA uploads data to the PC through the fx2 chip
  wire          usb_fifo_wrempty;
  wire [15:0]   usb_data_out;
  wire 			 usb_data_valid;
  wire [15:0]	 usb_fifo_wrdata;
  wire 			 usb_fifo_wrreq;
  wire [10:0]	 usb_fifo_usedw;
  wire [1:0]    fx2_faddr0;//FX2 FIFO address lines of the SlaveFIFO of the USB2.0 chip
  wire          fx2_slrd0;//FX2 SlaveFIFO read control of the USB2.0 chip, active low
  wire          fx2_slwr0;//FX2 SlaveFIFO write control of the USB2.0 chip, active low
  wire          fx2_sloe0;//FX2 SlaveFIFO output enable of the USB2.0 chip, active low
  wire          fx2_flagc0;//FX2 Endpoint 6 full flag of the USB2.0 chip
  wire          fx2_flagb0; //FX2 Endpoint 2 empty flag of the USB2.0 chip
  wire          fx2_pkt_end0;//End-of-packet flag
  wire          fx2_slcs0;
  
  wire [15:0]   fx2_fdata1;
  wire [1:0]    fx2_faddr1;//FX2 FIFO address lines of the SlaveFIFO of the USB2.0 chip
  wire          fx2_slrd1;//FX2 SlaveFIFO read control of the USB2.0 chip, active low
  wire          fx2_slwr1;//FX2 SlaveFIFO write control of the USB2.0 chip, active low
  wire          fx2_sloe1;//FX2 SlaveFIFO output enable of the USB2.0 chip, active low
  wire          fx2_flagc1;//FX2 Endpoint 6 full flag of the USB2.0 chip
  wire          fx2_flagb1;//FX2 Endpoint 2 empty flag of the USB2.0 chip
  wire          fx2_pkt_end1;//End-of-packet flag
  wire          fx2_slcs1;
  //CMD
  wire [7:0] 	cmd_addr;
  wire [31:0]	cmd_data;
  wire 			cmdvalid;
  wire [7:0]    adc_ch_sel;
  wire [31:0]   set_sample_num;
  wire [31:0]	set_sample_speed; 
  wire          start_sample;
  
  //wr_fifo Interface
  wire          wrfifo_clr;
  wire [15:0]   wrfifo_din;
  wire          wrfifo_wren;
  wire          wrfifo_full;
  //rd_fifo Interface
  wire          rdfifo_empty;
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
  wire          clk_50M;
  wire          ad_sample_en;
  
  assign led = {pll_locked};

  assign s_axi_aclk        = loc_clk100m;
  assign s_axi_resetn      = pll_locked;
  wire          pl_reset_n;

  assign pl_reset_n = ps2pl_resetn_0 & reset_n;
  assign reset_pre     = ~pll_locked;
  //PS Release reset first; the PL logic reset is released 20 clock cycles later
  always@(posedge loc_clk100m or posedge reset_pre)
  begin
    if(reset_pre)
      reset_sync <= {20{1'b1}};
    else
      reset_sync <= reset_sync << 1;
  end

  assign reset = reset_sync[19];
  
  assign rw_switch = (inout_switch || (usb_fifo_wrempty == 0 ))?1'd1:1'd0;
  //inout_switch being 1 is a sufficient condition for rw_switch to be 1,
  //If usb_fifo_wrempty is not 1,
  //usbfifo has not been fully read; allow more time until it reports 0
  assign fx2_fdata=rw_switch? fx2_fdata1 : 16'dz;
  
  assign fx2_faddr=rw_switch ? fx2_faddr1 : fx2_faddr0;
  assign fx2_sloe=rw_switch ? fx2_sloe1 : fx2_sloe0;
  assign fx2_slwr=rw_switch ? fx2_slwr1 : fx2_slwr0;
  assign fx2_slrd=rw_switch ? fx2_slrd1 : fx2_slrd0;
  assign fx2_pkt_end=rw_switch ? fx2_pkt_end1 : fx2_pkt_end0;
  assign fx2_slcs=rw_switch ? fx2_slcs1 : fx2_slcs0;
  
  pll pll
  (
    // Clock out ports
    .clk_out1 (loc_clk100m     ), // output clk_out1
    .clk_out2 (clk_50M         ),
    // Status and control signals
    .resetn   (pl_reset_n), // input reset
    .locked   (pll_locked      ), // output locked
    // Clock in ports
    .clk_in1  (ps2pl_clk50m_0  )  // input clk_in1
  );

  //USB Stream receive control module: keeps reading endpoint 2 and outputs the data directly
  usb_stream_out usb_stream_out(
      .clk (clk_50M),
      .fx2_fdata (fx2_fdata), //  FX2 SlaveFIFO data lines of the USB2.0 chip
      .fx2_faddr (fx2_faddr0), //  FX2 FIFO address lines of the SlaveFIFO of the USB2.0 chip
      .fx2_slrd (fx2_slrd0),  //  FX2 SlaveFIFO read control of the USB2.0 chip, active low
      .fx2_slwr (fx2_slwr0),  //  FX2 SlaveFIFO write control of the USB2.0 chip, active low
      .fx2_sloe (fx2_sloe0),  //  FX2 SlaveFIFO output enable of the USB2.0 chip, active low
      .fx2_flagc (fx2_flagc ), //  FX2 Endpoint 6 full flag of the USB2.0 chip
      .fx2_flagb (fx2_flagb ), //  FX2 Endpoint 2 empty flag of the USB2.0 chip
      .fx2_ifclk (fx2_ifclk ), //  FX2 Interface clock of the USB2.0 chip
      .fx2_pkt_end (fx2_pkt_end0),	//End-of-packet flag
      .fx2_slcs (fx2_slcs0),
      .reset_n (reset_n),
      
      .data_out (usb_data_out),	
      //USB data received through the FPGA. It comes from the PC through the fx2 chip to FPGA
      
      .data_valid (usb_data_valid),	
      //Valid flag of the USB data received through the FPGA. While the FPGA reads data this stays high towards FX2
      
      .source_ready (~rw_switch)	
      //Permission from the data consumer, e.g. when the FPGA buffer FIFO has room for one USB frame, data may be read from the Slave FIFO. When the FPGA can accept a frame it outputs
  );
  
  ////////////The module below parses the received signal into address, data and valid; the address tells whether the data is the sample start, the sample count or the sample channel////////////
  usb_cmd usb_cmd_inst(
      .Clk (fx2_ifclk),
      .Reset_n (!reset),
      .rx_data (usb_data_out),
      .rx_done (usb_data_valid),
      .address (cmd_addr),
      .data (cmd_data),
      .cmdvalid (cmdvalid)
  );
  
   usb_cmd_rx usb_cmd_rx(
	  .clk (fx2_ifclk),
	  .reset (reset),
	  .adc_ch_sel (adc_ch_sel),
	  .set_sample_num (set_sample_num),
	  .set_sample_speed(set_sample_speed),   
	  .start_sample (start_sample),
	  .cmdvalid (cmdvalid),
	  .cmd_addr (cmd_addr),
	  .cmd_data (cmd_data)
    );
 reg start_sample_r1,start_sample_r2;
  always@(posedge clk_50M)
  begin
       start_sample_r1<=start_sample;
       start_sample_r2<=start_sample_r1;
  end
  
   wire [7:0]adc_data_flag;
   wire [15:0]adc_data_mult_ch; 
   
     //AD7606 Controller driver module
    ad7606_driver ad7606_driver(
        .Clk(clk_50M),
        .Reset_n(!reset),
        .Go(1),
        .Speed_Set(set_sample_speed),
        .Conv_Done(),
        .ad7606_cs_n_o(ad7606_cs_n_o), 
        .ad7606_rd_n_o(ad7606_rd_n_o), 
        .ad7606_busy_i(ad7606_busy_i), 
        .ad7606_db_i(ad7606_db_i), 
        .ad7606_os_o(ad7606_os_o), 
        .ad7606_reset_o(ad7606_reset_o), 
        .ad7606_convst_o(ad7606_convst_o), 
		.data_flag(adc_data_flag),
		.data_mult_ch(adc_data_mult_ch),
        .data1(),
        .data2(), 
        .data3(), 
        .data4(), 
        .data5(), 
        .data6(), 
        .data7(), 
        .data8()
    );
	
  state_ctrl state_ctrl(
    .clk (clk_50M),
    .reset (reset),
    .fx2_clear (fx2_clear),
    .inout_switch (inout_switch),

    .start_sample (start_sample_r2),
    .set_sample_num (set_sample_num),
    .adc_ch_sel(adc_ch_sel),
    .adc_data_flag(adc_data_flag),
    
    .rdfifo_empty (rdfifo_empty),
    .rdfifo_clr (rdfifo_clr),
    .rdfifo_rden (rdfifo_rden),
    .rdfifo_dout (rdfifo_dout),

    .wrfifo_full (wrfifo_full),
    .wrfifo_clr (wrfifo_clr),
    .ad_sample_en (ad_sample_en),
//    .adc_data_en    (adc_data_en   ),

    .usb_fifo_wrreq (usb_fifo_wrreq),
    .usb_fifo_wrdata (usb_fifo_wrdata),
    .usb_fifo_usedw (usb_fifo_usedw )
  );

   //USB Data stream transmit control module
  usb_stream_in usb_stream_in(
    .reset_n   (!reset),
    .fx2_fdata (fx2_fdata1), //FX2 SlaveFIFO data lines of the USB2.0 chip
    .fx2_faddr (fx2_faddr1), //FX2 FIFO address lines of the SlaveFIFO of the USB2.0 chip
    .fx2_slrd (fx2_slrd1), //FX2 SlaveFIFO read control of the USB2.0 chip, active low
    .fx2_slwr (fx2_slwr1), //FX2 SlaveFIFO write control of the USB2.0 chip, active low
    .fx2_sloe (fx2_sloe1), //FX2 SlaveFIFO output enable of the USB2.0 chip, active low
    .fx2_flagc (fx2_flagc), //FX2 Endpoint 6 full flag of the USB2.0 chip
    .fx2_flagb (fx2_flagb), //FX2 Endpoint 2 empty flag of the USB2.0 chip
    .fx2_ifclk (fx2_ifclk), //FX2 Interface clock of the USB2.0 chip
    .fx2_pkt_end (fx2_pkt_end1), //End-of-packet flag
    .fx2_slcs (fx2_slcs1),

    .usb_fifo_wrclk (clk_50M),
    .usb_fifo_wrdata(usb_fifo_wrdata),
    .usb_fifo_wrreq (usb_fifo_wrreq),
    .usb_fifo_usedw (usb_fifo_usedw),
    .usb_fifo_wrempty(usb_fifo_wrempty)
  );
  
  reg RestartReq_ddr0,RestartReq_ddr1;
  always@(loc_clk100m)
  begin
     RestartReq_ddr0 <= start_sample;
     RestartReq_ddr1 <= RestartReq_ddr0;
  end
	

  fifo_axi4_adapter #(
    .FIFO_DW                (16                   ),
    .WR_AXI_BYTE_ADDR_BEGIN (DDR_BASE_ADDR + 1'b1 ),
    .WR_AXI_BYTE_ADDR_END   (DDR_BASE_ADDR + 16'd65535),
    .RD_AXI_BYTE_ADDR_BEGIN (DDR_BASE_ADDR + 1'b1 ),
    .RD_AXI_BYTE_ADDR_END   (DDR_BASE_ADDR + 16'd65535),

    .AXI_DATA_WIDTH         (64                   ),
    .AXI_ADDR_WIDTH         (32                   ),
    .AXI_ID                 (4'b0000              ),
    .AXI_BURST_LEN          (8'd15                )  //axi burst length = 16
  )fifo_axi4_adapter_inst
  (
    .start               (RestartReq_ddr1),
    //clock reset
    .clk                 (loc_clk100m         ),
    .reset               (reset               ),
    //wr_fifo Interface
    .wrfifo_clr          (wrfifo_clr          ),
    .wrfifo_clk          (clk_50M             ),
    .wrfifo_wren         ((adc_data_flag & adc_ch_sel)  && ad_sample_en ),
    .wrfifo_din          (adc_data_mult_ch    ),
    .wrfifo_full         (wrfifo_full         ),
    .wrfifo_wr_cnt       (                    ),
    //rd_fifo Interface
    .rdfifo_clr          (rdfifo_clr          ),
    .rdfifo_clk          (clk_50M             ),
    .rdfifo_rden         (rdfifo_rden         ),
    .rdfifo_dout         (rdfifo_dout         ),
    .rdfifo_empty        (rdfifo_empty        ),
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
    .pl2ps_axi_0_arregion(s_axi_arregion      ),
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
    .pl2ps_axi_0_awregion(s_axi_awregion      ),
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