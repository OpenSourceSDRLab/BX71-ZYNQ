/////////////////////////////////////////////////////////////////////////////////
// Copyright (c) OpenSourceSDRLab - https://www.opensourcesdrlab.com
// 
// Create Date: 2020/07/20 00:00:00
// Design Name: uart_rtc8563_hex8
// Module Name: uart_adjust_time
// Project Name: uart_rtc8563_hex8
// Target Devices: XC7A35T-2FGG484I
// Tool Versions: Vivado 2018.3
// Description: Time adjustment module fed from the UART
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module uart_adjust_time(
    //System clock reset
    input clk, //System clock input, 50M
    input reset_n, //Reset input, active low
    
    input [7:0]uart_rx_data   , //UART receive data
    input uart_data_valid, //UART receive data valid flag

    input set_done,//Time or date setting done
    output reg set_time       , //Set-time enable
    output  [23:0]set_time_data  , //Set-time data
    output set_date       , //Set-date enable
    output  [31:0]set_date_data    //Set-date data
);

//UART command format for adjusting the time
//           header         + year+month+day+weekday+hour+minute+second
//0x01 + 0x03 + 0x02 + 0x04 + year+month+day+weekday+hour+minute+second
  reg [87:0]rx_cmd_data;
  wire      cmd_checked;     //If true, a frame header was detected and the received time is written to the clock chip
  reg       cmd_checked_dly1;
  reg       set_state;       //0:set time, 1: set date

  always @ (posedge clk or negedge reset_n)
  begin
    if (!reset_n)
      rx_cmd_data <= 'd0;
    else if (uart_data_valid)
      rx_cmd_data <= {rx_cmd_data[79:0], uart_rx_data};
    else
      rx_cmd_data <= rx_cmd_data;
  end

  assign cmd_checked = (rx_cmd_data[87:56] == 32'h01030204);

  //After a valid adjustment command, the time is set first, then the date is updated
  always @ (posedge clk or negedge reset_n)
  begin
    if (!reset_n)
      cmd_checked_dly1 <= 1'b0;
    else
      cmd_checked_dly1 <= cmd_checked;
  end

  //Step 1: set the time and make sure it succeeds
  always @ (posedge clk or negedge reset_n)
  begin
    if (!reset_n)
      set_time <= 1'b0;
    else if(set_done)
      set_time <= 1'b0;
    else if(cmd_checked && (!cmd_checked_dly1))
      set_time <= 1'b1;
  end

  assign set_time_data = rx_cmd_data[23:0];               //Time adjustment data, 00:23:20

  always @ (posedge clk or negedge reset_n)
  begin
    if (!reset_n)
      set_state <= 1'b0;
    else if(set_time)
      set_state <= 1'b1;
    else if(set_date)
      set_state <= 1'b0;
  end

  //Step 2: after the time is set, enable date setting
  assign set_date = (set_done & (set_state == 1)) ? 1'b1 : 1'b0;
  assign set_date_data = {rx_cmd_data[55:40], rx_cmd_data[31:24], rx_cmd_data[39:32]};//Date adjustment data, 19-05-01

endmodule
