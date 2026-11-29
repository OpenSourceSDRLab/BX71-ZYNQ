`timescale 1ns/1ps
module mdio_bit_shift_tb;
    reg             mdc;         //Clock interface
    wire            mdio;        //Data interface
    reg             rst_n;       //Module reset, active low
    reg             if_read;     //Direction: 1 = read, 0 = write
    reg      [4:0]  phy_addr;    //phy Address
    reg      [4:0]  reg_addr;    //reg Address
    reg      [15:0] wrdata;      //Data written to the phy register
    reg             start;       //Start transfer flag
    wire            done;        //Operation complete flag
    wire     [15:0] rddata;      //phy Data read from the register
    
    pullup PUP(mdio);  //Model the external pull-up resistor
    mdio_bit_shift DUT(
        .mdc      (mdc      ),
        .mdio     (mdio     ),
        .rst_n    (rst_n    ),
        .if_read  (if_read  ),
        .phy_addr (phy_addr ),
        .reg_addr (reg_addr ),
        .wrdata   (wrdata   ),
        .start    (start    ),
        .done     (done     ),
        .rddata   (rddata   )
    );
    always #10 mdc = ~mdc;
    initial begin
        mdc = 1;
        rst_n = 0;
        if_read = 0;
        phy_addr = 5'b00000;
        reg_addr = 5'b00000;
        wrdata = 16'd0;
        start = 0;
        #201;

        rst_n = 1;
        if_read = 0;
        phy_addr = 5'b00101;
        reg_addr = 5'b00000;
        wrdata = 16'h2100;
        @(posedge mdc);
        start = 1;
        @(posedge done);
        #200;
        $stop; 
    end
endmodule
