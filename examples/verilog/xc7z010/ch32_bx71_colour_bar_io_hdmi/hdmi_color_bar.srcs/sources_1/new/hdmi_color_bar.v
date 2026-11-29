`timescale 1ns / 1ps

module hdmi_color_bar(
    input clk50M,
    input reset_n,
    output tmds_clk_p,
    output tmds_clk_n,
    output [2:0]tmds_data_p,
    output [2:0]tmds_data_n
);
    
    wire pixelclk;
    wire pixelclk5x;
    wire [23:0]disp_data;
    wire locked;
    wire disp_data_req;
    wire [11:0]visible_hcount;
    wire [11:0]visible_vcount;
    wire ClkDisp;
    wire Disp_HS;
    wire Disp_VS;
    wire [7:0]Disp_Red;
    wire [7:0]Disp_Green;
    wire [7:0]Disp_Blue;
    wire Disp_DE;
    wire Disp_PCLK;
    
    parameter DISP_WIDTH  = 1280;
    parameter DISP_HEIGHT = 720;
    
    colour_bar_dat_gen
    #(
        .DISP_WIDTH(DISP_WIDTH),
        .DISP_HEIGHT(DISP_HEIGHT)
    )colour_bar_dat_gen
    (
        .clk_50M(clk50M),
        .reset_n(reset_n),
        .disp_data_req(disp_data_req),
        .visible_hcount(visible_hcount),
        .visible_vcount(visible_vcount),
        .disp_data(disp_data)
    );
    
        vga_pll vga_pll
    (
        // Clock out ports
        .clk_out1(ClkDisp), // output clk_out1
        // Status and control signals
        .resetn(reset_n), // input reset,active low
        .locked(), // output locked
        // Clock in ports
        .clk_in1(clk50M)  // input clk_in1
    );     

    
    disp_driver(
        .ClkDisp(ClkDisp),
        .Rst_p(!reset_n),
        
        .Data(disp_data),
        .DataReq(disp_data_req),
        
        .H_Addr(visible_hcount),
        .V_Addr(visible_vcount),
        
        .Disp_HS(Disp_HS),
        .Disp_VS(Disp_VS),
        .Disp_Red(Disp_Red),
        .Disp_Green(Disp_Green),
        .Disp_Blue(Disp_Blue),
        .Frame_Begin(),
        .Disp_DE(Disp_DE),
        .Disp_PCLK(Disp_PCLK)
    );
       
      hdmi_pll hdmi_pll
   (
    // Clock out ports
    .clk_out1(pixelclk),     // output clk_out1
    .clk_out2(pixelclk5x),     // output clk_out2
    // Status and control signals
    .resetn(reset_n), // input resetn
    .locked(locked),       // output locked
   // Clock in ports
    .clk_in1(Disp_PCLK));      // input clk_in1
    
    dvi_encoder dvi_encoder(
        .pixelclk(pixelclk),
        .pixelclk5x(pixelclk5x),
        .rst_p(!locked),
        .blue_din(Disp_Blue),
        .green_din(Disp_Green),
        .red_din(Disp_Red),
        .hsync(Disp_HS),
        .vsync(Disp_VS),
        .de(Disp_DE),
        .tmds_clk_p(tmds_clk_p),
        .tmds_clk_n(tmds_clk_n),
        .tmds_data_p(tmds_data_p),
        .tmds_data_n(tmds_data_n)
    );

endmodule
