`timescale 1ns / 1ps
/////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date   : 2021/10/20 00:00:00
// Module Name   : uart_ddr3_tft_hdmi_sobel
// Description   : Receive an image over UART, sobel detection, PS DDR3 buffer, TFT display
// 
// Dependencies  : 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
/////////////////////////////////////////////////////////////////////////////////
//`define USE_TEST_DATA
`define DISP_MODE    2'd3   //Modes 0 and 1: black-to-blue gradient, mode 2: colour bars, mode 3: colour bars+logo

module uart_ddr3_tft_hdmi_sobel(
  //user
  input           reset_n          ,
  output          led              ,
  input           key_in0          ,
  //TFT Interface
  output [15:0]   TFT_rgb          , //TFT Data output
  output          TFT_hs           , //TFT Horizontal sync signal
  output          TFT_vs           , //TFT Vertical sync signal
  output          TFT_clk          , //TFT Pixel clock
  output          TFT_de           , //TFT Data enable
  output          TFT_pwm          , //TFT Backlight control
  //Rx uart Interface
  input           uart_rx          ,
  //HDMI
    output        tmds_clk_p,
    output        tmds_clk_n,
    output [2:0]  tmds_data_p,
    output [2:0]  tmds_data_n,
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
//Resolution_800x480  Pixel clock is 33MHz
parameter IMAGE_WIDTH  = 800;
parameter IMAGE_HEIGHT = 480;

//PL DDR base address used here, leaving some space for the PS
parameter DDR_BASE_ADDR = 32'h1800000;

//*********************************
//Internal connect
//*********************************
  //clock
  wire          ps2pl_clk50m_0; //System clock input, 50MHz
  wire          ps2pl_resetn_0; //Reset input
  wire          pll_locked;
  wire          loc_clk50m;
  wire          loc_clk100m;
  wire          disp_clk;
  wire          disp_clk5x;
  wire          reset;
  //
  wire [15:0]   image_data;
  wire          image_data_valid;
  wire          image_data_hs;
  wire          image_data_vs;
  //tft
  wire          frame_begin;
  wire          disp_data_req;
  wire [15:0]   disp_data;
  //VGA
  wire [4:0]Disp_Red;
  wire [5:0]Disp_Green;
  wire [4:0]Disp_Blue;
  //wr_fifo Interface
  wire          wrfifo_clr;
  wire [15:0]   wrfifo_din;
  wire          wrfifo_wren;
  //rd_fifo Interface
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
  //
  wire          clock;

  assign loc_clk50m        = ps2pl_clk50m_0;
  assign s_axi_aclk        = loc_clk100m;

  wire          pl_reset_n;
  wire          reset_pre;
  reg  [19:0]   reset_sync;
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
  assign s_axi_resetn = ~reset;

  `ifdef USE_TEST_DATA
    assign clock = loc_clk50m;
  
    test_dat_gen #(
      .DISP_WIDTH    (IMAGE_WIDTH/2  ),
      .DISP_HEIGHT   (IMAGE_HEIGHT     ),
      .DATA_WIDTH    (16               ),
      .DISP_MODE     (`DISP_MODE        )
    )
    test_dat_gen_inst(
      .clk           (clock      ),
      .reset         (reset         ),
      .gen_en        (1'b1            ),
      .test_dat      (image_data       ),
      .test_dat_vaild(image_data_valid ),
      .test_dat_hs   (                ),
      .test_dat_vs   (                ),
      .test_dat_col  (                ),
      .test_dat_row  (                )
    );
 
 `else
    assign clock = loc_clk100m;
    
    uart_byte_rx#(
      .CLK_FRQ(100_000_000)
    )
    uart_byte_rx(
      .Clk      (clock     ),
      .Reset_n    (!reset           ),
        
      .Baud_Set (3'd5            ), //1562500bps
      .uart_rx  (uart_rx         ),
        
      .Data(uart_byte       ),
      .Rx_Done  (uart_byte_vaild )
    );
    
      bit8_trans_bit16 bit8_trans_bit16
  (
    .clk             (clock     ),
    .reset_p         (reset           ),

    .bit8_in         (uart_byte       ),
    .bit8_in_valid   (uart_byte_vaild ),

    .bit16_out       (image_data      ),
    .bit16_out_valid (image_data_valid)
  );
  `endif
  
  pll pll
  (
    // Clock out ports
    .clk_out1 (loc_clk100m     ), // output clk_out1
    .clk_out2 (disp_clk        ), // output clk_out2
    .clk_out3 (disp_clk5x      ),
    // Status and control signals
    .resetn   (pl_reset_n  ), // input reset
    .locked   (pll_locked      ), // output locked
    // Clock in ports
    .clk_in1  (ps2pl_clk50m_0  )  // input clk_in1
  );

  image_rx_ctrl#(
    .DISP_WIDTH        (IMAGE_WIDTH         ),
    .DISP_HEIGHT       (IMAGE_HEIGHT        )
  )
  image_rx_ctrl(
   .clk                (clock         ),
   .reset_p            (reset            ),
   .image_data_valid   (image_data_valid   ),
   .image_data_hcnt    (    ),
   .image_data_vcnt    (    ),
   .image_data_hs      (image_data_hs      ),
   .image_data_vs      (image_data_vs      ),
   .frame_rx_done_flip (led )
  );

//---------------------------------------------
//image processing
//---------------------------------------------
  wire [7:0] image_gray_data;
  wire       image_gray_data_valid;
  wire [15:0]image_stitche_data;
  wire       image_stitche_data_valid;
  wire       image_gray_data_hs;
  wire       image_gray_data_vs; 

  rgb2gray
  #(
    .PROC_METHOD ( "FORMULA" )//"AVERAGE"     :Averaging method
                              //or "FORMULA"  :Direct formula method
                              //or "LUT"      :Look-up table method
  )rgb2gray
  (
    .clk        (clock                ),//input
    .reset_p    (reset                   ),//input
    .rgb_valid  (image_data_valid          ),//input
    .rgb_hs     (image_data_hs             ),//input
    .rgb_vs     (image_data_vs             ),//input
    .red_8b_i   ({image_data[15:11],3'b000}),//input     [7:0]
    .green_8b_i ({image_data[10:5],2'b00}  ),//input     [7:0]
    .blue_8b_i  ({image_data[4:0],3'b000}  ),//input     [7:0]

    .gray_8b_o  (image_gray_data           ),//output    [7:0]
    .gray_valid (image_gray_data_valid     ),//output reg
    .gray_hs    (image_gray_data_hs        ),//output reg
    .gray_vs    (image_gray_data_vs        ) //output reg
  );

    //threshold adjust
  wire key0_flag;
  wire key0_state;
  reg  [7:0] sobel_threshold;
  wire       sobel_data;
  wire       sobel_data_valid; 
  reg        key_in0_flip;

  key_filter key_filter(
    .clk       (loc_clk50m),//input       Module global clock input, 50M
    .reset_p   (reset   ),//input       Reset input
    .key_in    (key_in0   ),//input       Key input

    .key_flag  (key0_flag ),//output reg  Key flag
    .key_state (key0_state) //output reg  Key state
  );
  
  always@(posedge loc_clk50m or posedge reset)
    if(reset)
      sobel_threshold <= 'd128;
    else if(~key0_state && key0_flag)
      sobel_threshold <= sobel_threshold + 'd8;

  always@(posedge loc_clk50m or posedge reset)
    if(reset)
      key_in0_flip <= 1'b0;
    else if(~key0_state && key0_flag)
      key_in0_flip <= ~key_in0_flip;

  sobel
  #(
    .DATA_WIDTH ( 8 )
  )sobel
  (
    .clk            (clock              ),//input     pixel clk
    .reset_p        (reset                 ),//input
    .data_in        (image_gray_data         ),//input     [DATA_WIDTH-1:0]
    .data_in_valid  (image_gray_data_valid   ),//input
    .data_in_hs     (image_gray_data_hs      ),//input
    .data_in_vs     (image_gray_data_vs      ),//input
    .threshold      (sobel_threshold         ),//input     [DATA_WIDTH-1:0]

    .data_out       (sobel_data              ),//output    [DATA_WIDTH-1:0]
    .data_out_valid (sobel_data_valid        ),//output reg
    .data_out_hs    (                        ),//output reg
    .data_out_vs    (                        ) //output reg
  );

image_stitche_x
#(
    .DATA_WIDTH        ( 16          ),  //16 or 24
    //image1_in: 400*480
    .IMAGE1_WIDTH_IN   ( IMAGE_WIDTH/2),
    .IMAGE1_HEIGHT_IN  ( IMAGE_HEIGHT ),
    //image2_in: 400*480
    .IMAGE2_WIDTH_IN   ( IMAGE_WIDTH/2),
    .IMAGE2_HEIGHT_IN  ( IMAGE_HEIGHT ),
    //image_out: 800*480
    .IMAGE_WIDTH_OUT   ( IMAGE_WIDTH  ),
    .IMAGE_HEIGHT_OUT  ( IMAGE_HEIGHT )
)image_stitche_x(
  .clk_image1_in      (clock           ),
  .clk_image2_in      (clock           ),
  .clk_image_out      (loc_clk100m           ),
  .reset_p            (reset              ),

  .rst_busy_o         (                     ),
  .image_in_ready_o   (                     ),

  .image1_data_pixel_i({image_gray_data[7:3],image_gray_data[7:2],image_gray_data[7:3]}),
  .image1_data_valid_i(image_gray_data_valid     ),

  .image2_data_pixel_i({16{sobel_data}}),
  .image2_data_valid_i(sobel_data_valid),

  .data_out_ready_i   (1'b0                 ),
  .data_pixel_o       (image_stitche_data   ),
  .data_valid_o       (image_stitche_data_valid)
);


  assign wrfifo_clr  = reset;
  assign wrfifo_wren = image_stitche_data_valid;
  assign wrfifo_din  = image_stitche_data;

  assign rdfifo_clr  = reset || frame_begin;
  assign rdfifo_rden = disp_data_req;
  assign disp_data   = rdfifo_dout;

  //Display module
  disp_driver disp_driver(
    .ClkDisp     (disp_clk       ),
    .Rst_p       (reset          ),

    .Data        (disp_data      ),
    .DataReq     (disp_data_req  ),

    .H_Addr      (               ),
    .V_Addr      (               ),

    .Disp_HS     (TFT_hs         ),
    .Disp_VS     (TFT_vs         ),
    .Disp_Red    (Disp_Red ),
    .Disp_Green  (Disp_Green  ),
    .Disp_Blue   (Disp_Blue   ),
    .Frame_Begin (frame_begin    ),
    .Disp_DE     (TFT_de         ),
    .Disp_PCLK   (TFT_clk        )
  );
  assign TFT_rgb = {Disp_Red,Disp_Green,Disp_Blue};
  assign TFT_pwm = 1'b1;


  fifo_axi4_adapter #(
    .FIFO_DW                (16                   ),
    .WR_AXI_BYTE_ADDR_BEGIN (DDR_BASE_ADDR + 1'b1 ),
    .WR_AXI_BYTE_ADDR_END   (DDR_BASE_ADDR + IMAGE_WIDTH*IMAGE_HEIGHT*2),
    .RD_AXI_BYTE_ADDR_BEGIN (DDR_BASE_ADDR + 1'b1 ),
    .RD_AXI_BYTE_ADDR_END   (DDR_BASE_ADDR + IMAGE_WIDTH*IMAGE_HEIGHT*2),

    .AXI_DATA_WIDTH         (64                   ),
    .AXI_ADDR_WIDTH         (32                   ),
    .AXI_ID                 (4'b0000              ),
    .AXI_BURST_LEN          (8'd15                )  //axi burst length = 16
  )fifo_axi4_adapter_inst
  (
    //clock reset
    .clk                 (loc_clk100m         ),
    .reset               (reset               ),
    //wr_fifo Interface
    .wrfifo_clr          (wrfifo_clr          ),
    .wrfifo_clk          (loc_clk100m         ),
    .wrfifo_wren         (wrfifo_wren         ),
    .wrfifo_din          (wrfifo_din          ),
    .wrfifo_full         (                    ),
    .wrfifo_wr_cnt       (                    ),
    //rd_fifo Interface
    .rdfifo_clr          (rdfifo_clr          ),
    .rdfifo_clk          (disp_clk            ),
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
  
	wire [7:0] disp_blue_8b;
	wire [7:0] disp_green_8b;
	wire [7:0] disp_red_8b;
	assign disp_blue_8b  = {Disp_Blue,Disp_Blue[2:0]};
	assign disp_green_8b = {Disp_Green,Disp_Green[1:0]};
	assign disp_red_8b   = {Disp_Red,Disp_Red[2:0]};
    dvi_encoder u0
    (
        .pixelclk        (disp_clk      ),
        .pixelclk5x      (disp_clk5x    ),
        .rst_p           (reset         ),
        .blue_din        (disp_blue_8b  ),
        .green_din       (disp_green_8b ),
        .red_din         (disp_red_8b   ),
        .hsync           (TFT_hs        ),
        .vsync           (TFT_vs        ),
        .de              (TFT_de        ),
        .tmds_clk_p      (tmds_clk_p    ),
        .tmds_clk_n      (tmds_clk_n    ),
        .tmds_data_p     (tmds_data_p   ),
        .tmds_data_n     (tmds_data_n   )
    );
    

endmodule
