`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/06/2025 05:35:27 PM
// Design Name: 
// Module Name: fifo_simple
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


module fifo_simple #(parameter DEPTH=32)(
  input  wire clk, rst,
  input  wire wr_en, input  wire [7:0] din,
  input  wire rd_en, output reg  [7:0] dout,
  output wire empty, full
);
  localparam AW = $clog2(DEPTH);
  reg [7:0] mem[0:DEPTH-1];
  reg [AW:0] wptr, rptr;
  assign empty = (wptr==rptr);
  assign full  = (wptr[AW-1:0]==rptr[AW-1:0]) && (wptr[AW]!=rptr[AW]);
  always @(posedge clk) begin
    if (rst) begin wptr<=0; rptr<=0; dout<=0; end
    else begin
      if (wr_en && !full)  begin mem[wptr[AW-1:0]] <= din; wptr <= wptr+1; end
      if (rd_en && !empty) begin dout <= mem[rptr[AW-1:0]]; rptr <= rptr+1; end
    end
  end
endmodule

