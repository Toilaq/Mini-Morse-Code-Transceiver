`timescale 1ns/1ps
`default_nettype none
module uart_rx #(
  parameter integer DIV = 868  // clk cycles per bit (100MHz / 115200 ≈ 868)
)(
  input  wire clk,
  input  wire rst,
  input  wire rx,              // serial input (idle high)
  output reg  [7:0] data_out,
  output reg        data_valid,
  output reg        busy
);

  reg [15:0] cnt;
  reg [3:0]  bit;
  reg [7:0]  shift;
  reg        rx_q;

  // sync the line (one FF is fine for sim; 2 FF if you like)
  always @(posedge clk) rx_q <= rx;

  always @(posedge clk) begin
    if (rst) begin
      busy       <= 1'b0;
      data_valid <= 1'b0;
      cnt <= 0; bit <= 0; shift <= 8'h00;
    end else begin
      data_valid <= 1'b0;

      if (!busy) begin
        // detect start (high->low)
        if (rx_q == 1'b0) begin
          busy <= 1'b1;
          cnt  <= DIV + (DIV>>1); // wait 1.5 bit to land at middle of bit0
          bit  <= 4'd0;
        end
      end else begin
        // receiving
        if (cnt == 0) begin
          shift[bit] <= rx_q;  // sample middle of current bit
          bit <= bit + 1'b1;
          if (bit == 4'd7) begin
            // next sample would be stop bit; wait 1 bit then finish
            cnt <= DIV;  // stop bit
            bit <= 4'd8;
          end else if (bit == 4'd8) begin
            // end: latch byte
            data_out  <= shift;
            data_valid<= 1'b1;
            busy      <= 1'b0;
          end else begin
            cnt <= DIV;
          end
        end else begin
          cnt <= cnt - 1'b1;
        end
      end
    end
  end
endmodule
`default_nettype wire
