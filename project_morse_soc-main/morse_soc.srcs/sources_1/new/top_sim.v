`timescale 1ns/1ps
`default_nettype none

module top_sim(
  input  wire clk,
  input  wire rst
);
  // timing
  wire       tick_1ms, tick_T;
  reg [15:0] T_ms = 16'd100;   // 100 ms dot for sim

  // simple producer -> FIFO -> encoder
  reg        prod_wr   = 1'b0;
  reg [7:0]  prod_data = 8'h00;

  wire       enc_ready;
  wire [7:0] enc_ch;
  wire       enc_valid;
  wire       Q_empty;
  wire       led;

  // clocks / timing
  clk_div UDIV (
    .clk(clk), .rst(rst),
    .tick_1ms(tick_1ms)
  );

  morse_timing UT (
    .clk(clk), .rst(rst),
    .tick_1ms(tick_1ms),
    .T_ms(T_ms),
    .tick_T(tick_T)
  );

  // FIFO
  fifo_simple #(32) Q (
    .clk(clk), .rst(rst),
    .wr_en(prod_wr), .din(prod_data),
    .rd_en(enc_ready && !Q_empty),
    .dout(enc_ch),
    .empty(Q_empty), .full()
  );

  // handshake into encoder
  assign enc_valid = !Q_empty;

  // encoder
  morse_encoder ENC (
    .clk(clk), .rst(rst), .tick_T(tick_T),
    .ch_in(enc_ch), .ch_in_valid(enc_valid), .ch_in_ready(enc_ready),
    .led(led)
  );

  // NOTE: testbench (tb_top) should drive prod_wr/prod_data via tasks/force.
endmodule

`default_nettype wire
