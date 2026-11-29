//Copyright 1986-2018 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2018.3 (win64) Build 2405991 Thu Dec  6 23:38:27 MST 2018
//Date        : Mon May 20 14:20:06 2024
//Host        : Holden running 64-bit major release  (build 9200)
//Command     : generate_target System_wrapper.bd
//Design      : System_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module System_wrapper
   (DDR_addr,
    DDR_ba,
    DDR_cas_n,
    DDR_ck_n,
    DDR_ck_p,
    DDR_cke,
    DDR_cs_n,
    DDR_dm,
    DDR_dq,
    DDR_dqs_n,
    DDR_dqs_p,
    DDR_odt,
    DDR_ras_n,
    DDR_reset_n,
    DDR_we_n,
    FIXED_IO_ddr_vrn,
    FIXED_IO_ddr_vrp,
    FIXED_IO_mio,
    FIXED_IO_ps_clk,
    FIXED_IO_ps_porb,
    FIXED_IO_ps_srstb,
    Key_tri_io,
    ds_0,
    io0_o_0,
    sck_o_0,
    sh_cp_0,
    ss_o_0,
    st_cp_0);
  inout [14:0]DDR_addr;
  inout [2:0]DDR_ba;
  inout DDR_cas_n;
  inout DDR_ck_n;
  inout DDR_ck_p;
  inout DDR_cke;
  inout DDR_cs_n;
  inout [3:0]DDR_dm;
  inout [31:0]DDR_dq;
  inout [3:0]DDR_dqs_n;
  inout [3:0]DDR_dqs_p;
  inout DDR_odt;
  inout DDR_ras_n;
  inout DDR_reset_n;
  inout DDR_we_n;
  inout FIXED_IO_ddr_vrn;
  inout FIXED_IO_ddr_vrp;
  inout [53:0]FIXED_IO_mio;
  inout FIXED_IO_ps_clk;
  inout FIXED_IO_ps_porb;
  inout FIXED_IO_ps_srstb;
  inout [6:0]Key_tri_io;
  output ds_0;
  output io0_o_0;
  output sck_o_0;
  output sh_cp_0;
  output [0:0]ss_o_0;
  output st_cp_0;

  wire [14:0]DDR_addr;
  wire [2:0]DDR_ba;
  wire DDR_cas_n;
  wire DDR_ck_n;
  wire DDR_ck_p;
  wire DDR_cke;
  wire DDR_cs_n;
  wire [3:0]DDR_dm;
  wire [31:0]DDR_dq;
  wire [3:0]DDR_dqs_n;
  wire [3:0]DDR_dqs_p;
  wire DDR_odt;
  wire DDR_ras_n;
  wire DDR_reset_n;
  wire DDR_we_n;
  wire FIXED_IO_ddr_vrn;
  wire FIXED_IO_ddr_vrp;
  wire [53:0]FIXED_IO_mio;
  wire FIXED_IO_ps_clk;
  wire FIXED_IO_ps_porb;
  wire FIXED_IO_ps_srstb;
  wire [0:0]Key_tri_i_0;
  wire [1:1]Key_tri_i_1;
  wire [2:2]Key_tri_i_2;
  wire [3:3]Key_tri_i_3;
  wire [4:4]Key_tri_i_4;
  wire [5:5]Key_tri_i_5;
  wire [6:6]Key_tri_i_6;
  wire [0:0]Key_tri_io_0;
  wire [1:1]Key_tri_io_1;
  wire [2:2]Key_tri_io_2;
  wire [3:3]Key_tri_io_3;
  wire [4:4]Key_tri_io_4;
  wire [5:5]Key_tri_io_5;
  wire [6:6]Key_tri_io_6;
  wire [0:0]Key_tri_o_0;
  wire [1:1]Key_tri_o_1;
  wire [2:2]Key_tri_o_2;
  wire [3:3]Key_tri_o_3;
  wire [4:4]Key_tri_o_4;
  wire [5:5]Key_tri_o_5;
  wire [6:6]Key_tri_o_6;
  wire [0:0]Key_tri_t_0;
  wire [1:1]Key_tri_t_1;
  wire [2:2]Key_tri_t_2;
  wire [3:3]Key_tri_t_3;
  wire [4:4]Key_tri_t_4;
  wire [5:5]Key_tri_t_5;
  wire [6:6]Key_tri_t_6;
  wire ds_0;
  wire io0_o_0;
  wire sck_o_0;
  wire sh_cp_0;
  wire [0:0]ss_o_0;
  wire st_cp_0;

  IOBUF Key_tri_iobuf_0
       (.I(Key_tri_o_0),
        .IO(Key_tri_io[0]),
        .O(Key_tri_i_0),
        .T(Key_tri_t_0));
  IOBUF Key_tri_iobuf_1
       (.I(Key_tri_o_1),
        .IO(Key_tri_io[1]),
        .O(Key_tri_i_1),
        .T(Key_tri_t_1));
  IOBUF Key_tri_iobuf_2
       (.I(Key_tri_o_2),
        .IO(Key_tri_io[2]),
        .O(Key_tri_i_2),
        .T(Key_tri_t_2));
  IOBUF Key_tri_iobuf_3
       (.I(Key_tri_o_3),
        .IO(Key_tri_io[3]),
        .O(Key_tri_i_3),
        .T(Key_tri_t_3));
  IOBUF Key_tri_iobuf_4
       (.I(Key_tri_o_4),
        .IO(Key_tri_io[4]),
        .O(Key_tri_i_4),
        .T(Key_tri_t_4));
  IOBUF Key_tri_iobuf_5
       (.I(Key_tri_o_5),
        .IO(Key_tri_io[5]),
        .O(Key_tri_i_5),
        .T(Key_tri_t_5));
  IOBUF Key_tri_iobuf_6
       (.I(Key_tri_o_6),
        .IO(Key_tri_io[6]),
        .O(Key_tri_i_6),
        .T(Key_tri_t_6));
  System System_i
       (.DDR_addr(DDR_addr),
        .DDR_ba(DDR_ba),
        .DDR_cas_n(DDR_cas_n),
        .DDR_ck_n(DDR_ck_n),
        .DDR_ck_p(DDR_ck_p),
        .DDR_cke(DDR_cke),
        .DDR_cs_n(DDR_cs_n),
        .DDR_dm(DDR_dm),
        .DDR_dq(DDR_dq),
        .DDR_dqs_n(DDR_dqs_n),
        .DDR_dqs_p(DDR_dqs_p),
        .DDR_odt(DDR_odt),
        .DDR_ras_n(DDR_ras_n),
        .DDR_reset_n(DDR_reset_n),
        .DDR_we_n(DDR_we_n),
        .FIXED_IO_ddr_vrn(FIXED_IO_ddr_vrn),
        .FIXED_IO_ddr_vrp(FIXED_IO_ddr_vrp),
        .FIXED_IO_mio(FIXED_IO_mio),
        .FIXED_IO_ps_clk(FIXED_IO_ps_clk),
        .FIXED_IO_ps_porb(FIXED_IO_ps_porb),
        .FIXED_IO_ps_srstb(FIXED_IO_ps_srstb),
        .Key_tri_i({Key_tri_i_6,Key_tri_i_5,Key_tri_i_4,Key_tri_i_3,Key_tri_i_2,Key_tri_i_1,Key_tri_i_0}),
        .Key_tri_o({Key_tri_o_6,Key_tri_o_5,Key_tri_o_4,Key_tri_o_3,Key_tri_o_2,Key_tri_o_1,Key_tri_o_0}),
        .Key_tri_t({Key_tri_t_6,Key_tri_t_5,Key_tri_t_4,Key_tri_t_3,Key_tri_t_2,Key_tri_t_1,Key_tri_t_0}),
        .ds_0(ds_0),
        .io0_o_0(io0_o_0),
        .sck_o_0(sck_o_0),
        .sh_cp_0(sh_cp_0),
        .ss_o_0(ss_o_0),
        .st_cp_0(st_cp_0));
endmodule
