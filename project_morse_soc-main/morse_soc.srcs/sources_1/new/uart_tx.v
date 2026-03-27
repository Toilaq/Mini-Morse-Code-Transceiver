`timescale 1ns/1ps
`default_nettype none
module uart_tx #(
  parameter integer DIV = 868  // clk cycles per bit (100MHz / 115200 ≈ 868)
)(
  input  wire clk,
  input  wire rst,
  input  wire [7:0] data_in,
  input  wire       data_valid,  // pulse: request to send
  output wire       data_ready,  // high when idle/ready to accept
  output reg        tx           // serial output (idle high)
);

  reg        busy;
  reg [15:0] cnt;
  reg [3:0]  bit;
  reg [9:0]  sh;   // {stop(1), data[7:0], start(0)}

  assign data_ready = ~busy;

  always @(posedge clk) begin
    if (rst) begin
      busy <= 1'b0; tx <= 1'b1; cnt <= 0; bit <= 0; sh <= 10'h3FF;
    end else begin
      if (!busy) begin
        tx <= 1'b1;  // idle
        if (data_valid) begin
          sh   <= {1'b1, data_in, 1'b0}; // stop + data + start
          busy <= 1'b1;
          bit  <= 4'd0;
          cnt  <= DIV;
          tx   <= 1'b0;                   // start bit
        end
      end else begin
        if (cnt == 0) begin
          bit <= bit + 1'b1;
          sh  <= {1'b1, sh[9:1]};         // shift right, pad high
          tx  <= sh[1];                   // next line level
          cnt <= DIV;
          if (bit == 4'd9) begin
            busy <= 1'b0;                 // done (after stop)
            tx   <= 1'b1;
          end
        end else begin
          cnt <= cnt - 1'b1;
        end
      end
    end
  end
endmodule
`default_nettype wire
