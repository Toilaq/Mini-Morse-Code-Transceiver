`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/06/2025 05:37:59 PM
// Design Name: 
// Module Name: morse_rev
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


// Reverse lookup: given (bits,len) -> ASCII ch.
// Bits are MSB-first, 0=DOT, 1=DASH (same packing as the encoder ROM).
module morse_rev(
  input  wire [7:0] bits,
  input  wire [3:0] len,
  output reg  [7:0] ch
);
  // Helper macro: compare upper 'len' bits of 'bits' to a literal.
  // We align codes at the MSB; unused lower bits are don't-care.
  function match(input [7:0] b, input [7:0] pat, input [3:0] l);
    reg [7:0] mask;
  begin
    mask  = l==0 ? 8'h00 : (8'hFF << (8-l));
    match = ((b & mask) == (pat & mask)) && (l!=0);
  end
  endfunction

  always @* begin
    ch = "?";

    // Letters (ITU-R)
    if (match(bits, 8'b01_000000, 4'd2) && len==2) ch="A"; // .-
    else if (match(bits, 8'b1000_0000, 4'd4) && len==4) ch="B"; // -...
    else if (match(bits, 8'b1010_0000, 4'd4) && len==4) ch="C"; // -.-.
    else if (match(bits, 8'b100_00000, 4'd3) && len==3) ch="D"; // -..
    else if (match(bits, 8'b0_0000000, 4'd1) && len==1) ch="E"; // .
    else if (match(bits, 8'b0010_0000, 4'd4) && len==4) ch="F"; // ..-.
    else if (match(bits, 8'b110_00000, 4'd3) && len==3) ch="G"; // --.
    else if (match(bits, 8'b0000_0000, 4'd4) && len==4) ch="H"; // ....
    else if (match(bits, 8'b00_000000, 4'd2) && len==2) ch="I"; // ..
    else if (match(bits, 8'b0111_0000, 4'd4) && len==4) ch="J"; // .---
    else if (match(bits, 8'b101_00000, 4'd3) && len==3) ch="K"; // -.-
    else if (match(bits, 8'b0100_0000, 4'd4) && len==4) ch="L"; // .-..
    else if (match(bits, 8'b11_000000, 4'd2) && len==2) ch="M"; // --
    else if (match(bits, 8'b10_000000, 4'd2) && len==2) ch="N"; // -.
    else if (match(bits, 8'b111_00000, 4'd3) && len==3) ch="O"; // ---
    else if (match(bits, 8'b0110_0000, 4'd4) && len==4) ch="P"; // .--.
    else if (match(bits, 8'b1101_0000, 4'd4) && len==4) ch="Q"; // --.-
    else if (match(bits, 8'b010_00000, 4'd3) && len==3) ch="R"; // .-.
    else if (match(bits, 8'b000_00000, 4'd3) && len==3) ch="S"; // ...
    else if (match(bits, 8'b1_0000000, 4'd1) && len==1) ch="T"; // -
    else if (match(bits, 8'b001_00000, 4'd3) && len==3) ch="U"; // ..-
    else if (match(bits, 8'b0001_0000, 4'd4) && len==4) ch="V"; // ...-
    else if (match(bits, 8'b011_00000, 4'd3) && len==3) ch="W"; // .--
    else if (match(bits, 8'b1001_0000, 4'd4) && len==4) ch="X"; // -..-
    else if (match(bits, 8'b1011_0000, 4'd4) && len==4) ch="Y"; // -.--
    else if (match(bits, 8'b1100_0000, 4'd4) && len==4) ch="Z"; // --..

    // Digits
    else if (match(bits, 8'b01111_000, 4'd5) && len==5) ch="1"; // .----
    else if (match(bits, 8'b00111_000, 4'd5) && len==5) ch="2"; // ..---
    else if (match(bits, 8'b00011_000, 4'd5) && len==5) ch="3"; // ...--
    else if (match(bits, 8'b00001_000, 4'd5) && len==5) ch="4"; // ....-
    else if (match(bits, 8'b00000_000, 4'd5) && len==5) ch="5"; // .....
    else if (match(bits, 8'b10000_000, 4'd5) && len==5) ch="6"; // -....
    else if (match(bits, 8'b11000_000, 4'd5) && len==5) ch="7"; // --...
    else if (match(bits, 8'b11100_000, 4'd5) && len==5) ch="8"; // ---..
    else if (match(bits, 8'b11110_000, 4'd5) && len==5) ch="9"; // ----.
    else if (match(bits, 8'b11111_000, 4'd5) && len==5) ch="0"; // -----
  end
endmodule

