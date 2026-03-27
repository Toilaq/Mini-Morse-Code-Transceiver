`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/06/2025 05:35:27 PM
// Design Name: 
// Module Name: tb_top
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


`timescale 1ns/1ps
module tb_top;
  reg clk=0, rst=1;
  always #5 clk = ~clk; // 100 MHz

  top_sim DUT(.clk(clk), .rst(rst));

  // task to push a byte into FIFO producer
  task push_char(input [7:0] c);
    begin
      @(negedge clk);
      force DUT.prod_data = c;
      force DUT.prod_wr   = 1'b1;
      @(negedge clk);
      force DUT.prod_wr   = 1'b0;
      release DUT.prod_data;
      release DUT.prod_wr;
    end
  endtask

  initial begin
    // reset
    repeat(10) @(negedge clk);
    rst = 0;

    // push "SOS " (83,79,83,32)
    push_char("S");
    push_char("O");
    push_char("S");
    push_char(" ");

    // run long enough to see the pattern
    #200000000; // 0.2s sim time; increase if needed
    $finish;
  end

  // simple LED monitor (prints when LED toggles)
  reg led_q;
  always @(posedge clk) begin
    led_q <= DUT.led;
    if (led_q ^ DUT.led) $display("%0t ns: LED=%0d",$time, DUT.led);
  end
endmodule

