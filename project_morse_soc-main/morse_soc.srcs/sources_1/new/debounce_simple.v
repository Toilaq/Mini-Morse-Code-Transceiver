`timescale 1ns/1ps
`default_nettype none
module debounce_simple #(
    parameter integer COUNT_MAX = 2_000_000   // 16ms at 125 MHz
)(
    input  wire clk,
    input  wire rst,
    input  wire din,      // raw button (active-high)
    output reg  dout      // stable output
);

    reg din_q;  // remembers last sampled input
    reg [31:0] cnt;  // counts how long input stays unchanged

    always @(posedge clk) begin
        if (rst) begin
            din_q <= 0;
            dout  <= 0;
            cnt   <= 0;
        end else begin
            if (din != din_q) begin
                // input changed → start counter
                din_q <= din;
                cnt   <= 0;
            end else begin
                if (cnt < COUNT_MAX)
                    cnt <= cnt + 1;
                else
                    dout <= din_q;
            end
        end
    end

endmodule
`default_nettype wire
