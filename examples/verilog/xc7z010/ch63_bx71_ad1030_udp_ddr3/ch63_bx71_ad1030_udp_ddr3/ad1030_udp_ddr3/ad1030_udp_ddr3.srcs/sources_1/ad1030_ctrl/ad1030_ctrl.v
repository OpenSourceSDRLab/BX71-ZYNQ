module ad1030_ctrl(
    input clk_50M,
    input reset_n,
    input ad_sample_en,
    input [1:0]ChannelSel,
    input [31:0]ADC_Speed_Set,
    input [9:0] ad_in1,
    input [9:0] ad_in2,

    output adc_data_en,
    output[15:0] ad_out,
    output ad_out_valid
);
    speed_ctrl speed_ctrl(
        .clk(clk_50M),
        .reset_n(reset_n),
        .ad_sample_en(ad_sample_en),
        .adc_data_en(adc_data_en),
        .div_set(ADC_Speed_Set)
    ); 

   ad_10bit_to_16bit ad_10bit_to_16bit
   (
         .clk   (clk_50M ),
         .ad_sample_en(ad_sample_en),
         .ch_sel(ChannelSel ),
         .ad_in1(ad_in1     ),
         .ad_in2(ad_in2     ),
         .ad_out(ad_out     ),
         .ad_out_valid(ad_out_valid)    
   );
   
endmodule