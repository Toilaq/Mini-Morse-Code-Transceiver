`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/06/2025 05:37:28 PM
// Design Name: 
// Module Name: tb_decode
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

`default_nettype none
module tb_decode;
  // 100 MHz clock + reset
  reg clk = 0, rst = 1;
  always #5 clk = ~clk;

  // Timebase: 1 ms tick and Morse T tick
  wire tick_1ms, tick_T;
  reg [15:0] T_ms = 16'd10;   // dot unit = 10 ms

  clk_div      UDIV (.clk(clk), .rst(rst), .tick_1ms(tick_1ms));
  morse_timing UT   (.clk(clk), .rst(rst), .tick_1ms(tick_1ms), .T_ms(T_ms), .tick_T(tick_T));

  // BYPASS debounce for simulation: drive classifier directly
  reg  btn = 0;   // IMPORTANT: reg, not wire
  wire tok_dot, tok_dash, tok_l_end, tok_w_end, tok_err;

  morse_classifier UCLS (
    .clk(clk), .rst(rst),
    .tick_T(tick_T),
    .btn(btn),                     // direct pushbutton
    .tok_dot(tok_dot), .tok_dash(tok_dash),
    .tok_l_end(tok_l_end), .tok_w_end(tok_w_end),
    .tok_err(tok_err)
  );

  // Decoder and monitor
  wire       ch_valid;
  wire [7:0] ch_out;

morse_decoder UDEC(
  .clk(clk), .rst(rst),
  .tok_dot(tok_dot), .tok_dash(tok_dash),
  .tok_l_end(tok_l_end), .tok_w_end(tok_w_end),
  .tok_err(tok_err),
  .ch_valid(ch_valid), .ch_out(ch_out)
);


  // === Utilities for timed stimulus in T units ===
  task wait_T(input integer n); integer i;
  begin for (i=0; i<n; i=i+1) @(posedge tick_T); end
  endtask

  task dot;  begin btn <= 1; wait_T(1); btn <= 0; wait_T(1); end endtask  // 1T press, 1T intra-gap
  task dash; begin btn <= 1; wait_T(3); btn <= 0; wait_T(1); end endtask  // 3T press, 1T intra-gap
  task lgap; begin                      wait_T(3);               end endtask // letter gap (released)
  task wgap; begin                      wait_T(7);               end endtask // word gap (released)

  // Optional: token debug (uncomment if needed)

//  always @(posedge clk) begin
//    if (tok_dot|tok_dash|tok_l_end|tok_w_end|tok_err)
//      $display("%0t ns TOK: .%0d -%0d L%0d W%0d E%0d",
//               $time, tok_dot, tok_dash, tok_l_end, tok_w_end, tok_err);
//  end


  // Print decoded characters
  always @(posedge clk)
    if (ch_valid)
      $display("%0t ns : decoded '%s' (0x%02h)", $time, ch_out, ch_out);

  // === Stimulus ===
  initial begin
    // reset
    repeat (10) @(negedge clk);
    rst <= 0;
    
    // S ( ... )
    dot(); dot(); dot(); lgap();

    // O ( --- )
    dash(); dash(); dash(); lgap();

    // S ( ... ) + space
    dot(); dot(); dot(); wgap();


    // Allow a bit of idle time, then finish
    wait_T(50);
    $finish;
  end
endmodule

