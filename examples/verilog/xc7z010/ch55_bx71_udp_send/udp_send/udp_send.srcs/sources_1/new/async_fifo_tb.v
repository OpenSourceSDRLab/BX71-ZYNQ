`timescale 1ns/1ns

module async_fifo_tb();
  reg reset;
  reg wrclk;
  reg wren;
  reg [15:0] wrdata;
  reg rdclk;
  reg rden;

initial begin
  wrclk = 1;
  forever #10 wrclk = ~wrclk;
end

initial begin
  rdclk = 1;
  forever #20 rdclk = ~rdclk;
end

initial begin
  reset = 1;
  #201;
  reset = 0;
end

initial begin
  wren = 0;
  wrdata = 0;
  @(negedge reset)
  @(posedge wrclk) #1;
  wren = 1;
  repeat(257) begin
    @(posedge wrclk);
    wrdata = wrdata + 1;
  end
  #1;
  wren = 0;
end

initial begin
  rden = 0;
  @(posedge wren)
  @(negedge wren) #1;
  rden = 1;
  repeat(257) begin
    @(posedge rdclk);
  end
  #1;
  rden = 0;

  #200;
  $stop;
end

async_fifo #(
  .DATA_WIDTH ( 16 ),
  .ADDR_WIDTH ( 4  ),
  .FULL_AHEAD ( 1  )
)async_fifo_inst
(
  .reset       (reset       ),
  //fifo wr
  .wrclk       (wrclk       ),
  .wren        (wren        ),
  .wrdata      (wrdata      ),
  .full        (            ),
  .almost_full (            ),
  .wrusedw     (            ),
  //fifo rd
  .rdclk       (rdclk       ),
  .rden        (rden        ),
  .rddata      (            ),
  .empty       (            ),
  .rdusedw     (            )
);

initial
begin
  $fsdbDumpfile("wave.fsdb");
  $fsdbDumpvars;
end

endmodule