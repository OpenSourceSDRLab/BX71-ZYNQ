`timescale 1ns/1ps
module mdio_bit_shift_tb;
    reg             Clk;
    wire            mdc;         //Clock interface
    wire            mdio;        //Data interface
    reg             rst_n;       //Module reset, active low
    reg             if_read;     //Direction: 1 = read, 0 = write
    reg      [4:0]  phy_addr;    //phy Address
    reg      [4:0]  reg_addr;    //reg Address
    reg      [15:0] wrdata;      //Data written to the phy register
    reg             start;       //Start transfer flag
    wire            done;        //Operation complete flag
    wire     [15:0] rddata;      //phy Data read from the register
    reg            Go;
    
    pullup PUP(mdio);  //Model the external pull-up resistor
    mdio_bit_shift DUT(
        .Clk      (Clk      ),
        .Rst_n    (rst_n    ),
        
        .Mode     (if_read  ),
        .Go       (Go),

        .Phy_addr (phy_addr ),
        .Reg_addr (reg_addr ),
        .Tx_Data   (wrdata   ),
        .Rx_Data   (rddata   ),
        .Trans_Done(done     ),
        
        .mdc      (mdc      ),
        .mdio     (mdio     )

    );
    
    initial Clk = 1;
    always #10 Clk = ~Clk;
    initial begin

        rst_n = 0;
        if_read = 0;
        Go = 0;
        phy_addr = 5'b00000;
        reg_addr = 5'b00000;
        wrdata = 16'd0;
        #201;

        rst_n = 1;
        #20;
        Go = 1;
        #20;
        Go = 0;
        if_read = 0;
        phy_addr = 5'b00001;
        reg_addr = 5'b00000;
        wrdata = 16'h2100;
        @(posedge mdc);
        @(posedge done);
        #200;
        $stop; 
    end
endmodule
