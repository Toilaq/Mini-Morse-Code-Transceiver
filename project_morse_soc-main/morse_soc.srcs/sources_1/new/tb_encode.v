`timescale 1ns/1ps
`default_nettype none

module tb_encode;
  // 100 MHz clk, active-high rst
  reg clk = 0, rst = 1;
  always #5 clk = ~clk;

  // timing: 1 ms and T tick (dot = 10 ms)
  wire tick_1ms, tick_T;
  reg  [15:0] T_ms = 16'd10;

  clk_div      UDIV (.clk(clk), .rst(rst), .tick_1ms(tick_1ms));
  morse_timing UT   (.clk(clk), .rst(rst), .tick_1ms(tick_1ms), .T_ms(T_ms), .tick_T(tick_T));

  // DUT
  reg        enc_valid;        // MUST be reg
  reg  [7:0] enc_ch;           // MUST be reg
  wire       enc_ready;
  wire       led;

  morse_encoder ENC (
    .clk(clk), .rst(rst), .tick_T(tick_T),
    .ch_in(enc_ch), .ch_in_valid(enc_valid), .ch_in_ready(enc_ready),
    .led(led)
  );

  // >>> ADDED: observe the encoder progressing each T
  always @(posedge clk) if (tick_T) begin
    $display("%0t ns  ready=%b led=%b  state=%0d  T_left=%0d  idx=%0d  len=%0d  bits=%02h",
             $time, enc_ready, led, ENC.state, ENC.T_left, ENC.idx, ENC.cur_len, ENC.cur_bits);
  end
  // <<< ADDED

  // ========== Handshake helpers ==========
  task send_char(input [7:0] ch);
  begin
    @(posedge clk);
    while (!enc_ready) @(posedge clk);

    enc_ch    <= ch;
    enc_valid <= 1'b1;
    @(posedge clk);
    enc_valid <= 1'b0;

    $display("%0t ns : queued '%s' (0x%02h)", $time, ch, ch);

    // wait while encoder works on this char
    wait (enc_ready == 1'b0);
    wait (enc_ready == 1'b1);
    @(posedge clk);
  end
  endtask

  // ========== Stimulus ==========
  initial begin
    enc_valid <= 1'b0;
    enc_ch    <= 8'h00;
    repeat (10) @(negedge clk);
    rst <= 1'b0;
    $display("%0t ns : TB deassert rst", $time);

    send_char("S");
    send_char("O");
    send_char("S");
    send_char(" ");

    // let it blink; with T_ms=10ms, give ~2 s
    repeat (2000) @(posedge tick_1ms);
    $finish;
  end
endmodule

`default_nettype wire
