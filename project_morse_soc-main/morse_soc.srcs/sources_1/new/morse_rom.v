// morse_rom.v - MSB-first packed symbols for morse_encoder
// For a letter with length L, we place its L bits in the MSB side:
//   idx=0 reads bit[7], idx=1 reads bit[6], ..., idx=L-1 reads bit[8-L].
// Dot = 0, Dash = 1.
`default_nettype none
module morse_rom(
  input  wire [7:0] ch,
  output reg  [7:0] bits,
  output reg  [3:0] len,
  output reg        is_space
);
  // helper to uppercase ASCII a..z -> A..Z
  wire [7:0] CH = (ch >= "a" && ch <= "z") ? (ch - 8'd32) : ch;

  always @* begin
    bits = 8'h00;
    len  = 4'd0;
    is_space = 1'b0;

    case (CH)
      // Space: special
      8'h20: begin is_space = 1'b1; bits = 8'h00; len = 4'd0; end

      // Letters A-Z
      "A": begin bits=8'b0100_0000; len=4'd2; end // .-
      "B": begin bits=8'b1000_0000; len=4'd4; end // -...
      "C": begin bits=8'b1010_0000; len=4'd4; end // -.-.
      "D": begin bits=8'b1000_0000; len=4'd3; end // -..
      "E": begin bits=8'b0000_0000; len=4'd1; end // .
      "F": begin bits=8'b0010_0000; len=4'd4; end // ..-.
      "G": begin bits=8'b1100_0000; len=4'd3; end // --.
      "H": begin bits=8'b0000_0000; len=4'd4; end // ....
      "I": begin bits=8'b0000_0000; len=4'd2; end // ..
      "J": begin bits=8'b0111_0000; len=4'd4; end // .---
      "K": begin bits=8'b1010_0000; len=4'd3; end // -.-
      "L": begin bits=8'b0100_0000; len=4'd4; end // .-..
      "M": begin bits=8'b1100_0000; len=4'd2; end // --
      "N": begin bits=8'b1000_0000; len=4'd2; end // -.
      "O": begin bits=8'b1110_0000; len=4'd3; end // ---
      "P": begin bits=8'b0110_0000; len=4'd4; end // .--.
      "Q": begin bits=8'b1101_0000; len=4'd4; end // --.-
      "R": begin bits=8'b0100_0000; len=4'd3; end // .-.
      "S": begin bits=8'b0000_0000; len=4'd3; end // ...
      "T": begin bits=8'b1000_0000; len=4'd1; end // -
      "U": begin bits=8'b0010_0000; len=4'd3; end // ..-
      "V": begin bits=8'b0001_0000; len=4'd4; end // ...-
      "W": begin bits=8'b0110_0000; len=4'd3; end // .--
      "X": begin bits=8'b1001_0000; len=4'd4; end // -..-
      "Y": begin bits=8'b1011_0000; len=4'd4; end // -.--
      "Z": begin bits=8'b1100_0000; len=4'd4; end // --..

      // Digits 0-9 (----- through ----.)
      "0": begin bits=8'b11111_000; len=4'd5; end // -----
      "1": begin bits=8'b01111_000; len=4'd5; end // .----
      "2": begin bits=8'b00111_000; len=4'd5; end // ..---
      "3": begin bits=8'b00011_000; len=4'd5; end // ...--
      "4": begin bits=8'b00001_000; len=4'd5; end // ....-
      "5": begin bits=8'b00000_000; len=4'd5; end // .....
      "6": begin bits=8'b10000_000; len=4'd5; end // -....
      "7": begin bits=8'b11000_000; len=4'd5; end // --...
      "8": begin bits=8'b11100_000; len=4'd5; end // ---..
      "9": begin bits=8'b11110_000; len=4'd5; end // ----.
    endcase
  end
endmodule
`default_nettype wire
