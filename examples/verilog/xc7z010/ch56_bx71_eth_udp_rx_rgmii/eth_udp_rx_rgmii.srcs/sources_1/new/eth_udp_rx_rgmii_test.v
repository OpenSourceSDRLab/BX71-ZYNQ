`timescale 1ns / 1ps

module eth_udp_rx_rgmii_test(
    input Clk,
    input reset_n,
    
    //Ethernet receive
    input rgmii_rx_clk,
    input [3:0]rgmii_rxd,
    input rgmii_rxdv,
    output eth_reset_n, //Ethernet reset
    output uart_tx
    );
   wire rgmii_rx_clk_i; 
   wire gmii_rx_clk; //Ethernet receive clock
   wire [7:0]gmii_rxd; //Ethernet receive data
   wire gmii_rxdv;  //Ethernet receive data valid
   wire reset_p;
   wire clk125m;
   wire [47:0] exter_mac;
   wire [31:0] exter_ip;
   wire [15:0] exter_port;
   wire [15:0] rx_data_length;
   wire        data_overflow;
   wire        rx_payload_valid;
   wire [7:0]  rx_payload_dat;
   wire        rx_pkt_done;
   wire        rx_pkt_err;
  
   wire fifo_rd_req;
   wire rx_empty;
   wire [7:0] dout;
   wire uart_send_en;
   wire uart_tx_done;
   wire [7:0] uart_tx_data;
   
   parameter LOCAL_MAC = 48'h00_0a_35_01_fe_c0;
   parameter LOCAL_IP = 32'hc0_a8_00_02;
   parameter LOCAL_PORT = 16'd5000;
   
   assign reset_p = ~reset_n;
   assign eth_reset_n = 1;
   
     clk_wiz_0 clk_wiz_0//Phase adjust
   (
    // Clock out ports
    .clk_out1(rgmii_rx_clk_i),     // output clk_out1
   // Clock in ports
    .clk_in1(rgmii_rx_clk));      // input clk_in1
   
  rgmii_to_gmii rgmii_to_gmii(
    .reset(reset_p),
    
    .rgmii_rx_clk(rgmii_rx_clk_i),
    .rgmii_rxd(rgmii_rxd),
    .rgmii_rxdv(rgmii_rxdv),
    
    .gmii_rx_clk(gmii_rx_clk),
    .gmii_rxdv(gmii_rxdv),
    .gmii_rxd(gmii_rxd),
    .gmii_rxer()
  );

   
  //Ethernet receive
  eth_udp_rx_gmii eth_udp_rx_gmii(
    .reset_p         (reset_p               ),

    .local_mac       (LOCAL_MAC             ),
    .local_ip        (LOCAL_IP              ),
    .local_port      (LOCAL_PORT            ),

    .clk125m_o       (clk125m               ),
    .exter_mac       (exter_mac             ),
    .exter_ip        (exter_ip              ),
    .exter_port      (exter_port            ),
    .rx_data_length  (rx_data_length        ),
    .data_overflow_i (data_overflow         ),
    .payload_valid_o (rx_payload_valid      ),
    .payload_dat_o   (rx_payload_dat        ),

    .one_pkt_done    (rx_pkt_done           ),
    .pkt_error       (rx_pkt_err            ),
    .debug_crc_check (                      ),

    .gmii_rx_clk     (gmii_rx_clk           ),
    .gmii_rxdv       (gmii_rxdv             ),
    .gmii_rxd        (gmii_rxd              )
  );
    ila_0 ila_0 (
	.clk(clk125m), // input wire clk


	.probe0(gmii_rxdv), // input wire [0:0]  probe0  
	.probe1(gmii_rxd), // input wire [7:0]  probe1 
	.probe2(rx_payload_valid), // input wire [0:0]  probe2 
	.probe3(rx_payload_dat) // input wire [7:0]  probe3
);
   
  fifo_generator_0 fifo (
      .rst(reset_p),                  // input wire rst
      .wr_clk(clk125m),            // input wire wr_clk
      .rd_clk(Clk),            // input wire rd_clk
      .din(rx_payload_dat),                  // input wire [7 : 0] din
      .wr_en(rx_payload_valid),              // input wire wr_en
      .rd_en(fifo_rd_req),              // input wire rd_en
      .dout(dout),                // output wire [7 : 0] dout
      .full(),                // output wire full
      .empty(rx_empty),              // output wire empty
      .wr_rst_busy(),  // output wire wr_rst_busy
      .rd_rst_busy()  // output wire rd_rst_busy
);

    uart_send_ctrl uart_send_ctrl(
        .clk(Clk),
        .reset_p(reset_p),
        .fifo_rd_data(dout),
        .fifo_empty(rx_empty),
        .fifo_rd_req(fifo_rd_req),
        
        .uart_tx_done(uart_tx_done),
        .uart_send_en(uart_send_en),
        .uart_tx_data(uart_tx_data)
    );

    uart_byte_tx uart_byte_tx(
        .clk(Clk),
        .reset_n(reset_n),
        
        .data_byte(uart_tx_data),
        .send_en(uart_send_en),
        .baud_set(3'd0),
        
        .uart_tx(uart_tx),
        .tx_done(uart_tx_done),
        .uart_state()
    );
endmodule
