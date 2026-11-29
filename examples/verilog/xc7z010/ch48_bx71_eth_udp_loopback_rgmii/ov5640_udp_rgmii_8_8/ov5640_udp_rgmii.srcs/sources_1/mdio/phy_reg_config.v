`timescale 1ns/1ns
module phy_reg_config#(
    parameter speed = 2'b01, //10 means gigabit, 01 100M, 00 10M
    parameter SYS_CLOCK = 50_000_000,		//System clock uses 50MHz
    parameter MDC_CLOCK = 2_000,	//MDC Bus clock uses 2kHz
    parameter MAX_CNT = 2 //Number of registers to configure
)
(
	clk,
	rst_n,
	phy_rst_n,
	rddata,
	phy_init_done,
	mdc,
	mdio
);
	input clk;
	input rst_n;
	output phy_rst_n;
	output [15:0] rddata;
	output phy_init_done;
	output mdc;
	inout mdio; 
        
	reg [21:0] reg_data;  //1 high bit (read/write) + 5-bit register address + 16-bit register data
	reg [21:0] mdio_data; //1 high bit (read/write) + 5-bit register address + 16-bit register data
	reg start;					 //Transfer start trigger
	wire done;      //Single transfer complete flag

	//Maximum count of the mdc clock counter
	localparam MDC_CNT_M = SYS_CLOCK/MDC_CLOCK/4 - 1;

	mdio_bit_shift mdio_bit_shift(
        .mdc        (mdc             ),
		.rst_n      (phy_rst_n       ),
		.if_read    (mdio_data[21]   ),
		.start      (start           ),
		.phy_addr   (5'b00101       ),
		.reg_addr   (mdio_data[20:16]),
		.wrdata    (mdio_data[15:0]  ),
		.rddata    (rddata          ),
		.done      (done             ),
		.mdio      (mdio             )
	);
	
	/*
	phy To reset, pull phy_rst_n low for at least 10ms, release it
	phy_rst_n, then wait at least another 30ms before accessing phy register
	*/
	wire Go; //is 1, start configuring the PHY registers
	reg [24:0] cnt;
	always @ (posedge clk or negedge rst_n)
	begin
		if (!rst_n)
			cnt <= 'd0;
		else if (cnt < 'd1_500_000)
			cnt <= cnt + 1'b1;
	end

	assign phy_rst_n = (cnt > 'd500_000);
	assign Go = (cnt > 'd1_500_000 - 1'b1);
	
	//PHY register configuration state control
	reg [1:0] state;
	reg [2:0] reg_cnt;

    always @ (negedge mdc)
    begin
        if (!Go) begin
            state <= 1'b0;
            start <= 1'b0;
            reg_cnt <= 'd0;
        end
        else if (reg_cnt < MAX_CNT) begin
            case (state)
                0:begin  //Start register write
                    start <= 1'b1;
                    state <= 1'b1;
                    mdio_data <= reg_data;
                end
                1:begin //Register write done
                    if (done) begin
                        start <= 1'b0;
                        state <= 1'b0;
                        reg_cnt <= reg_cnt + 1'b1;
                    end
                end
            endcase
        end
    end
	
	assign phy_init_done = (reg_cnt == MAX_CNT);

	//Configure registers
    always @ (reg_cnt)
    begin
        case (reg_cnt)
            0 : reg_data <= {1'b0, 5'd0, 16'h0900}; //Power down
            1 : reg_data <= {1'b0, 5'd0,16'h2140 & {2'h3,speed[0],6'h3f,speed[1],6'h3f}}; //Change the PHY speed and set full duplex
            			default: reg_data <= {1'b0, 5'd0, 16'h2100};
        endcase
    end	
	
	reg [19:0] div_cnt;
    always@(posedge clk or negedge rst_n)
    if (!rst_n)
        div_cnt <= 'd0;
    else if(div_cnt < MDC_CNT_M)
        div_cnt <= div_cnt + 1'b1;
    else
        div_cnt <= 'd0;

	wire mdc_pulse = div_cnt == MDC_CNT_M;
	
	reg mdc_clk;
    always@(posedge clk or negedge rst_n)
    if (!rst_n)
        mdc_clk <= 1'b0;
    else if(mdc_pulse)
        mdc_clk <= ~mdc_clk;
        
    assign mdc = mdc_clk;
	
endmodule
