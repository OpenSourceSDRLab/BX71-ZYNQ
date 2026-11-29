/////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date   : 2019/05/01 00:00:00
// Module Name   : usb_stream_in
// Description   : USB Data stream transmit control module
// 
// Dependencies  : 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
/////////////////////////////////////////////////////////////////////////////////

module usb_stream_in(
  reset_n,
  fx2_fdata,    //FX2 SlaveFIFO data lines of the USB2.0 chip
  fx2_faddr,    //FX2 FIFO address lines of the SlaveFIFO of the USB2.0 chip
  fx2_slrd,     //FX2 SlaveFIFO read control of the USB2.0 chip, active low
  fx2_slwr,     //FX2 SlaveFIFO write control of the USB2.0 chip, active low
  fx2_sloe,     //FX2 SlaveFIFO output enable of the USB2.0 chip, active low
  fx2_flagc,    //FX2 Endpoint 6 full flag of the USB2.0 chip
  fx2_flagb,    //FX2 Endpoint 2 empty flag of the USB2.0 chip
  fx2_ifclk,    //FX2 Interface clock of the USB2.0 chip
  fx2_pkt_end,  //End-of-packet flag
  fx2_slcs,

  usb_fifo_rst,
  usb_fifo_wrclk,
  usb_fifo_wrdata,
  usb_fifo_full,
  usb_fifo_wrreq,
  usb_fifo_usedw,
  usb_fifo_wrempty
);

  input reset_n;
  input usb_fifo_rst;
  output [15:0]fx2_fdata;
  input fx2_flagb;
  input fx2_flagc;
  input fx2_ifclk;

  output [1:0]fx2_faddr;
  output fx2_sloe;
  output fx2_slwr;
  output fx2_slrd;
  output fx2_pkt_end;
  output fx2_slcs;

  input usb_fifo_wrclk;
  input [15:0]usb_fifo_wrdata;
  input usb_fifo_wrreq;
  output [10:0]usb_fifo_usedw;
  output usb_fifo_wrempty;
  output usb_fifo_full;
  
  wire slrd_n;
  reg slwr_n;
  wire sloe_n;
  reg slrd_d_n;
  wire empty;

  wire [15:0] data_out1;

  parameter stream_in_idle   = 1'b0;
  parameter stream_in_write  = 1'b1;

  reg current_stream_in_state;
  reg next_stream_in_state;

  assign fx2_slwr = slwr_n;
  assign fx2_slrd = slrd_n;
  assign fx2_sloe = sloe_n;
  assign fx2_pkt_end = 1'b1;
  assign fx2_slcs = 1'b0;
  assign fx2_fdata[15:0] = data_out1[15:0];
  assign fx2_faddr = 2'b10;
  
  assign usb_fifo_wrempty=empty;

  assign slrd_n = 1;
  assign sloe_n = 1;

  //write control signal generation
  always@(*)begin
    if((current_stream_in_state == stream_in_write) & (fx2_flagc == 1'b1) & (~empty))
      slwr_n <= 1'b0;
    else
      slwr_n <= 1'b1;
  end

  //Stream_IN mode state machine 
  always@(posedge fx2_ifclk, negedge reset_n) begin
    if(reset_n == 1'b0)
      current_stream_in_state <= stream_in_idle;
        else
      current_stream_in_state <= next_stream_in_state;
  end

  //Stream_IN mode state machine combo
  always@(*) begin
    next_stream_in_state = current_stream_in_state;
    case(current_stream_in_state)
      stream_in_idle:begin
        if(fx2_flagc == 1'b1)
          next_stream_in_state = stream_in_write;
        else
          next_stream_in_state = stream_in_idle;
      end
      stream_in_write:begin
        if(fx2_flagc == 1'b0)
          next_stream_in_state = stream_in_idle;
        else
          next_stream_in_state = stream_in_write;
      end
      default:
        next_stream_in_state = stream_in_idle;
    endcase
  end

  fifo fifo(
    .rst (usb_fifo_rst),// input wire srst
    .wr_clk (usb_fifo_wrclk),            // input wire wr_clk
    .rd_clk (fx2_ifclk),            // input wire rd_clk
    .din (usb_fifo_wrdata),// input wire [15 : 0] din
    .wr_en (usb_fifo_wrreq),// input wire wr_en
    .rd_en (~slwr_n),// input wire rd_en
    .dout (data_out1),// output wire [15 : 0] dout
    .full (usb_fifo_full ),// output wire full
    .empty (empty),// output wire empty
    .wr_data_count (usb_fifo_usedw),// output wire [10 : 0] data_count
    .wr_rst_busy ( ),  // output wire wr_rst_busy
    .rd_rst_busy ( )  // output wire rd_rst_busy
  );

endmodule
