module pll_led(
    clk,
    rst_n,

    led
);
    
    input clk;
    input rst_n;
    output [3:0]led;
    
    wire clk_100m;
    wire clk_100m_phase;
    wire clk_200m;   
    wire clk_200m_duty;
    wire locked;
    
    clk_wiz_0 pll
    (
        // Clock out ports
        .clk_out1(clk_100m),     // output clk_out1
        .clk_out2(clk_100m_phase),     // output clk_out2
        .clk_out3(clk_200m),     // output clk_out3
        .clk_out4(clk_200m_duty),     // output clk_out4
        // Status and control signals
        .resetn(rst_n), // input resetn
        .locked(locked),       // output locked
        // Clock in ports
        .clk_in1(clk)
    );      // input clk_in1
    
        led_flip_ctrl #(
        .CNT_MAX(26'd50_000_000)
    )
    led0(
        .clk(clk_100m),
        .rst_n(locked),
        .led(led[0])
    );

    led_flip_ctrl #(
        .CNT_MAX(26'd50_000_000)
    )
    led1(
        .clk(clk_100m_phase),
        .rst_n(locked),
        .led(led[1])
    );

    led_flip_ctrl #(
        .CNT_MAX(26'd50_000_000)
    )
    led2(
        .clk(clk_200m),
        .rst_n(locked),
        .led(led[2])
    );

    led_flip_ctrl #(
        .CNT_MAX(26'd50_000_000)
    )
    led3(
        .clk(clk_200m_duty),
        .rst_n(locked),
        .led(led[3])
    );
    
endmodule
