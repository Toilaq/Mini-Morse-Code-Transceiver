`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/06/2025 05:35:27 PM
// Design Name: 
// Module Name: morse_timing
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


module morse_timing(
  input  wire clk, rst,
  input  wire tick_1ms,
  input  wire [15:0] T_ms,   // e.g., 100 for 100ms
  output reg  tick_T         // pulses once every T_ms
);
  reg [15:0] cnt;
  always @(posedge clk) begin
    if (rst) begin cnt<=0; tick_T<=0; end
    else if (tick_1ms) begin
      if (cnt==T_ms-1) begin cnt<=0; tick_T<=1; end
      else begin cnt<=cnt+1; tick_T<=0; end
    end
  end
endmodule

