// clk_div.v  -- 1 ms tick from any CLK_HZ
module clk_div #(
  parameter integer CLK_HZ = 125_000_000
)(
  input  wire clk,
  input  wire rst,
  output reg  tick_1ms
);
  localparam integer MS_TICKS = CLK_HZ/1000; // 125000 at 125 MHz
  localparam integer W = $clog2(MS_TICKS);
  reg [W-1:0] cnt;

  always @(posedge clk) begin
    if (rst) begin
      cnt <= 0;
      tick_1ms <= 1'b0;
    end else begin
      tick_1ms <= 1'b0;
      if (cnt == MS_TICKS-1) begin
        cnt <= 0;
        tick_1ms <= 1'b1;
      end else begin
        cnt <= cnt + 1'b1;
      end
    end
  end
endmodule
