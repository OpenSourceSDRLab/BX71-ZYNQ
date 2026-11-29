module usb_stream_in(
	reset_n,
	fx2_fdata,     //  FX2 SlaveFIFO data lines of the USB2.0 chip
	fx2_faddr,     //  FX2 FIFO address lines of the SlaveFIFO of the USB2.0 chip
	fx2_slrd,      //  FX2 SlaveFIFO read control of the USB2.0 chip, active low
	fx2_slwr,      //  FX2 SlaveFIFO write control of the USB2.0 chip, active low
	fx2_sloe,      //  FX2 SlaveFIFO output enable of the USB2.0 chip, active low
	fx2_flagc,     //  FX2 Endpoint 6 full flag of the USB2.0 chip
	fx2_flagb,     //  FX2 Endpoint 2 empty flag of the USB2.0 chip
	fx2_ifclk,     //  FX2 Interface clock of the USB2.0 chip
	fx2_pkt_end,   //  End-of-packet flag
	
	fifo_wrdata,
	fifo_wrreq,
	fifo_wrclk,
	fifo_wrusedw
);

	input reset_n;
	output [15:0]fx2_fdata;
	input fx2_flagb;
	input fx2_flagc;
	input fx2_ifclk;

	output [1:0]fx2_faddr;
	output fx2_sloe;
	output fx2_slwr;
	output fx2_slrd;
	output fx2_pkt_end;

	input [7:0]fifo_wrdata;
	input fifo_wrreq;
	input fifo_wrclk;
	output [14:0]fifo_wrusedw;

	wire slrd_n;
	reg slwr_n;
	wire sloe_n;
	reg slrd_d_n;

	wire [15:0] data_out1;

	parameter stream_in_idle   = 1'b0;
	parameter stream_in_write  = 1'b1;

	reg current_stream_in_state;
	reg next_stream_in_state;

	assign fx2_slwr = slwr_n;
	assign fx2_slrd = slrd_n;
	assign fx2_sloe = sloe_n;
	assign fx2_pkt_end = 1'b1;
	//assign fx2_fdata[15:0] = data_out1[15:0];
	assign fx2_fdata[15:0] = {data_out1[7:0],data_out1[15:8]};
	assign fx2_faddr = 2'b10;

	assign slrd_n = 1;
	assign sloe_n = 1;
	
	wire en;

	//write control signal generation
	always @ (*)
	if ((current_stream_in_state == stream_in_write) & (fx2_flagc == 1'b1))
		slwr_n <= 1'b0;
	else
		slwr_n <= 1'b1;
		
	//Stream_IN mode state machine 
	always @ (posedge fx2_ifclk, negedge reset_n)
    if (reset_n == 1'b0)
        current_stream_in_state <= stream_in_idle;
    else
        current_stream_in_state <= next_stream_in_state;

	//Stream_IN mode state machine combo
	always @ (*) begin
		next_stream_in_state = current_stream_in_state;
		case (current_stream_in_state)
			stream_in_idle:begin
				if((fx2_flagc == 1'b1) && en)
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

	wire [13:0]fifo_rdusedw;
  
    fifo fifo(
        .wr_clk        (fifo_wrclk   ),  // input wire wr_clk
        .rd_clk        (fx2_ifclk    ),  // input wire rd_clk
        .din           (fifo_wrdata  ),  // input wire [7 : 0] din
        .wr_en         (fifo_wrreq   ),  // input wire wr_en
        .rd_en         (~slwr_n      ),  // input wire rd_en
        .dout          (data_out1    ),  // output wire [15 : 0] dout
        .full          (             ),  // output wire full
        .empty         (             ),  // output wire empty
        .rd_data_count (fifo_rdusedw ),  // output wire [13 : 0] rd_data_count
        .wr_data_count (fifo_wrusedw )   // output wire [14 : 0] wr_data_count
    );
	
	assign en = (fifo_rdusedw >= 2048);
	
endmodule

