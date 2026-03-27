// debounce.v  - 32 ms default using the 1 ms tick you already have
module debounce #(parameter integer MS=32)(
  input  wire clk,
  input  wire rst,
  input  wire tick_1ms,   // 1 ms pulse (from clk_div)
  input  wire din,        // raw button
  output reg  dout        // clean level
);
  reg sync0, sync1, stable;
  reg [7:0] cnt;          // enough for MS up to 255

  always @(posedge clk) begin
    if (rst) begin
      sync0<=0; sync1<=0; stable<=0; dout<=0; cnt<=0;
    end else begin
      // 2-FF sync
      sync0 <= din;
      sync1 <= sync0;

      // sample at 1 ms rate
      if (tick_1ms) begin
        if (sync1 != stable) begin
          stable <= sync1;          // saw an edge → (re)arm counter
          cnt    <= MS[7:0];
        end else if (cnt != 0) begin
          cnt <= cnt - 1;
          if (cnt == 1) dout <= stable; // commit after MS ms stable
        end
      end
    end
  end
endmodule
