`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/06/2025 05:37:28 PM
// Design Name: 
// Module Name: morse_decoder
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


// morse_decoder.v — works with morse_classifier tokens
// morse_decoder.v - works with morse_classifier tokens
// morse_decoder.v - LSB-packed symbols: dot=0, dash=1, shift-left each symbol
`default_nettype none
module morse_decoder (
  input  wire       clk,
  input  wire       rst,
  input  wire       tok_dot,
  input  wire       tok_dash,
  input  wire       tok_l_end,
  input  wire       tok_w_end,
  input  wire       tok_err,

  output reg        ch_valid,
  output reg [7:0]  ch_out
);

  // Accumulator: LSB-packed, first symbol ends up in LSBs.
  reg [5:0] code;     // 0..31 used
  reg [2:0] len;      // 0..5

  // Emit utility
  task automatic emit(input [7:0] ch);
  begin
    ch_out   <= ch;
    ch_valid <= 1'b1;
    code     <= 6'd0;
    len      <= 3'd0;
  end
  endtask

  // Lookup for LSB-packed codes
  function automatic [7:0] decode_char;
    input [2:0] L;
    input [5:0] C;
    begin
      decode_char = 8'h3F; // '?'
      case (L)
        3'd1: case (C)
          6'd0: decode_char = "E";  // .
          6'd1: decode_char = "T";  // -
        endcase

        3'd2: case (C)
          6'd0: decode_char = "I";  // ..
          6'd1: decode_char = "A";  // .-
          6'd2: decode_char = "N";  // -.
          6'd3: decode_char = "M";  // --
        endcase

        3'd3: case (C)
          6'd0: decode_char = "S";  // ...
          6'd1: decode_char = "U";  // ..-
          6'd2: decode_char = "R";  // .-.
          6'd3: decode_char = "W";  // .--
          6'd4: decode_char = "D";  // -..
          6'd5: decode_char = "K";  // -.-
          6'd6: decode_char = "G";  // --.
          6'd7: decode_char = "O";  // ---
        endcase

        3'd4: case (C)
          6'd0:  decode_char = "H"; // ....
          6'd1:  decode_char = "V"; // ...-
          6'd2:  decode_char = "F"; // ..-.
          6'd4:  decode_char = "L"; // .-..
          6'd6:  decode_char = "P"; // .--.
          6'd7:  decode_char = "J"; // .---
          6'd8:  decode_char = "B"; // -...
          6'd9:  decode_char = "X"; // -..-
          6'd10: decode_char = "C"; // -.-.
          6'd11: decode_char = "Y"; // -.--
          6'd12: decode_char = "Z"; // --..
          6'd13: decode_char = "Q"; // --.-
        endcase

        3'd5: case (C)
          6'd15: decode_char = "1"; // .----
          6'd7:  decode_char = "2"; // ..---
          6'd3:  decode_char = "3"; // ...--
          6'd1:  decode_char = "4"; // ....-
          6'd0:  decode_char = "5"; // .....
          6'd16: decode_char = "6"; // -....
          6'd24: decode_char = "7"; // --...
          6'd28: decode_char = "8"; // ---..
          6'd30: decode_char = "9"; // ----.
          6'd31: decode_char = "0"; // -----
        endcase
      endcase
    end
  endfunction

  always @(posedge clk) begin
    if (rst) begin
      code     <= 0;
      len      <= 0;
      ch_out   <= 8'd0;
      ch_valid <= 1'b0;
    end else begin
      ch_valid <= 1'b0; // default

      // accumulate symbols (LSB-packed)
      if (tok_dot) begin
        if (len < 6) begin
          code <= (code << 1);             // add 0
          len  <= len + 1'b1;
        end else emit(8'h3F);
      end
      if (tok_dash) begin
        if (len < 6) begin
          code <= (code << 1) | 6'b000001; // add 1
          len  <= len + 1'b1;
        end else emit(8'h3F);
      end

      // letter end
if (tok_l_end) begin
  if (len != 0) emit( decode_char(len, code) );
  // else: ignore stray letter-end when no symbol collected
end


      // word end
      if (tok_w_end) begin
        if (len != 0) emit( decode_char(len, code) );
        else          emit(" "); // pure gap -> space
      end

      // explicit error
      if (tok_err) emit(8'h3F);
    end
  end
endmodule
`default_nettype wire




