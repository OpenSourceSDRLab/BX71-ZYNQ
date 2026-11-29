/////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date   : 2019/05/01 00:00:00
// Module Name   : fx2_stream_in_ov5640_rgb
// Description   : Camera capture, sent over USB
// 
// Dependencies  : 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
/////////////////////////////////////////////////////////////////////////////////

module fx2_stream_in_ov5640_rgb(
  //System clock reset
  input       clk50m        , //System clock input, 50MHz
  input       reset_n       , //Reset input
  //usb interface
  output      fx2_clear     ,
  ////usb_ctrl
  inout [15:0]fx2_fdata     ,
  input       fx2_flagb     ,
  input       fx2_flagc     ,
  input       fx2_ifclk     ,
  
  output [1:0]fx2_faddr     ,
  output      fx2_sloe      ,
  output      fx2_slwr      ,
  output      fx2_slrd      ,
  output      fx2_pkt_end   , 
  output      fx2_slcs      ,
  //camera interface
  output      camera_sclk   ,
  inout       camera_sdat   ,
  input       camera_vsync  ,
  input       camera_href   ,
  input       camera_pclk   ,
  input  [7:0]camera_data   ,
  output      camera_xclk   ,
  output      camera_rst_n ,

  //led
  output led         
);
  //*****************************
  //Set IMAGE Size  
  parameter IMAGE_WIDTH  = 800;
  parameter IMAGE_HEIGHT = 480;
  //*****************************
  //clock
  wire          pll_locked;
  wire          loc_clk50m;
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
  
  //USB Ctrl
  wire [1:0]fx2_faddr0;//FX2 FIFO address lines of the SlaveFIFO of the USB2.0 chip
  wire fx2_slrd0;//FX2 SlaveFIFO read control of the USB2.0 chip, active low
  wire fx2_slwr0;//FX2 SlaveFIFO write control of the USB2.0 chip, active low
  wire fx2_sloe0;//FX2 SlaveFIFO output enable of the USB2.0 chip, active low
  wire fx2_flagc0;//FX2 Endpoint 6 full flag of the USB2.0 chip
  wire fx2_flagb0; //FX2 Endpoint 2 empty flag of the USB2.0 chip
  wire fx2_pkt_end0;//End-of-packet flag
  wire fx2_slcs0;
  
  wire [15:0]fx2_fdata1;
  wire [1:0]fx2_faddr1;//FX2 FIFO address lines of the SlaveFIFO of the USB2.0 chip
  wire fx2_slrd1;//FX2 SlaveFIFO read control of the USB2.0 chip, active low
  wire fx2_slwr1;//FX2 SlaveFIFO write control of the USB2.0 chip, active low
  wire fx2_sloe1;//FX2 SlaveFIFO output enable of the USB2.0 chip, active low
  wire fx2_flagc1;//FX2 Endpoint 6 full flag of the USB2.0 chip
  wire fx2_flagb1;//FX2 Endpoint 2 empty flag of the USB2.0 chip
  wire fx2_pkt_end1;//End-of-packet flag
  wire fx2_slcs1;
  
  wire inout_switch;    
  //0: read Command from the PC to the FPGA   1: write, the FPGA uploads data to the PC through the fx2 chip
  wire rw_switch;
      
  wire usb_fifo_full;
  wire          usb_fifo_wrempty; 
  wire [15:0]   usb_fifo_wrdata;
  wire          usb_fifo_wrreq;
  wire [10:0]   usb_fifo_usedw;
 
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
  

  assign g_rst_p     = ~pll_locked;
  assign led         = {camera_init_done};
  assign camera_xclk = loc_clk24m;
  pll pll
  (
    // Clock out ports
    .clk_out1 (loc_clk50m  ), // output clk_out1
    .clk_out2 (loc_clk24m ), // output clk_out2
    // Status and control signals
    .resetn   (reset_n     ), // input reset
    .locked   (pll_locked  ), // output locked
    // Clock in ports
    .clk_in1  (clk50m      )  // input clk_in1
  );
  
  wire [15:0]usb_data_out;
  wire usb_data_valid;
  
  //USB Stream transmit control module: keeps reading endpoint 2 and outputs the data directly
  usb_stream_out usb_stream_out(
    .clk (loc_clk50m),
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
   
  wire [7:0]cmd_addr;
  wire [31:0]cmd_data;
  wire cmdvalid;
   ////////////The module below parses the received signal into address, data and valid; the address tells whether the data is the sample start, the sample count or the sample channel////////////
  usb_cmd usb_cmd_inst(
    .Clk (fx2_ifclk),
    .Reset_n (~g_rst_p),
    .rx_data (usb_data_out),
    .rx_done (usb_data_valid),
    .address (cmd_addr),
    .data (cmd_data),
    .cmdvalid (cmdvalid)
  );
  
  wire start_sample;
  //Command parser
 usb_cmd_rx usb_cmd_rx(
    .clk(fx2_ifclk),
    .reset(g_rst_p),
    .cmdvalid(cmdvalid),
    .cmd_addr(cmd_addr),
    .cmd_data(cmd_data),
    .start_sample(start_sample)
 );

  camera_init
  #(
    .SYS_CLOCK      ( 50_000_000   ),//System clock uses 50MHz
    .SCL_CLOCK      ( 400_000      ),//SCL Bus clock uses 400kHz
    .CAMERA_TYPE    ( "ov5640"     ),//"ov5640" or "ov7725"
    .IMAGE_TYPE     ( 0            ),// 0: RGB; 1: JPEG
    .IMAGE_WIDTH    ( IMAGE_WIDTH  ),// Image width
    .IMAGE_HEIGHT   ( IMAGE_HEIGHT ),// Image height
    .IMAGE_FLIP_EN  ( 0            ),// 0: No flip, 1: flip vertically
    .IMAGE_MIRROR_EN( 0            ) // 0: No mirror, 1: mirror horizontally
  )camera_init
  (
    .Clk         (loc_clk50m       ),
    .Rst_n       (~g_rst_p         ),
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
  
 wire ImageState;
  DVP_Capture DVP_Capture(
    .Rst_n      (~g_rst_p         ),//input
    .PCLK       (pclk_bufg_o      ),//input
    .Vsync      (camera_vsync     ),//input
    .Href       (camera_href      ),//input
    .Data       (camera_data      ),//input     [7:0]

    .ImageState (ImageState       ),//output reg
    .DataValid  (image_data_valid ),//output
    .DataPixel  (image_data       ),//output    [15:0]
    .DataHs     (image_data_hs    ),//output
    .DataVs     (image_data_vs    ),//output
    .Xaddr      (image_data_xaddr ),//output    [11:0],start is 1
    .Yaddr      (image_data_yaddr ) //output    [11:0],start is 1
  );
  
    reg[4:0] start_sample_r;
    always@(posedge fx2_ifclk)
    begin
        start_sample_r <= {start_sample_r[3:0],start_sample};           //Stretch start_sample so the start is seen and camera data goes out over USB
    end

  reg        image_data_vs_dly1;
  reg [15:0] image_data_dly1;
  reg        image_data_valid_dly1;

  always@(posedge pclk_bufg_o)
  begin
    image_data_vs_dly1    <= image_data_vs;
    image_data_dly1       <= image_data;
    image_data_valid_dly1 <= image_data_valid;
  end

    usb_send_ctrl usb_send_ctrl
    (
      .reset_p          (~reset_n)         ,

      .clk              (pclk_bufg_o)              ,  //pclk_bufg_o
      .data_i           (image_data_dly1),
      .data_valid_i     (image_data_valid_dly1)     ,
      .start_sample     (|start_sample_r)     , //Bitwise OR: start the transfer once start_sample appears anywhere in start_sample_r
      .camera_vs_start  (~image_data_vs_dly1 && image_data_vs),
      
      .usb_fifo_full    (usb_fifo_full),
      .inout_switch     (inout_switch)      ,
      .usb_fifo_wrreq   (usb_fifo_wrreq)    , //USB FIFO write request; once issued, USB starts sending data
      .fx2_clear        (fx2_clear)         ,//USB Clear
      .usb_fifo_wrdata  (usb_fifo_wrdata)    //USB Data to send
      );
    
  //USB Data stream transmit control module
  usb_stream_in usb_stream_in(
    .reset_n (~g_rst_p),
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

    .usb_fifo_wrclk (pclk_bufg_o),
    .usb_fifo_wrdata(usb_fifo_wrdata),
    .usb_fifo_full(usb_fifo_full),
    .usb_fifo_wrreq (usb_fifo_wrreq),
    .usb_fifo_usedw (usb_fifo_usedw),
    .usb_fifo_wrempty(usb_fifo_wrempty),
    .usb_fifo_rst(fx2_clear)
  );
  
endmodule