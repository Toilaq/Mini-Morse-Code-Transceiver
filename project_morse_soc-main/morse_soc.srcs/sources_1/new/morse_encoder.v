`timescale 1ns/1ps
`default_nettype none

module morse_encoder(
  input  wire       clk,
  input  wire       rst,
  input  wire       tick_T,          // 1-T pulse (from morse_timing)
  input  wire [7:0] ch_in,
  input  wire       ch_in_valid,
  output wire       ch_in_ready,
  output reg        led
);

  // --- Make a clean 1-cycle strobe from tick_T ---
  reg tickT_q;
  always @(posedge clk) tickT_q <= tick_T;
  wire t1 = tick_T & ~tickT_q;       // rising-edge one-shot

  // --- ROM outputs ---
  wire [7:0] bits_lut;
  wire [3:0] len_lut;
  wire       is_space_lut;
  morse_rom LUT(.ch(ch_in), .bits(bits_lut), .len(len_lut), .is_space(is_space_lut));

  // --- Encoder state ---
  reg  [7:0] cur_bits;
  reg  [3:0] cur_len;
  reg  [3:0] idx;                    // which symbol (0..len-1)
  reg  [3:0] T_left;                 // T units remaining in current phase
  reg        have_char;              // we latched a char
  reg        is_space;

  // Ready only when idle and no latched char
  localparam IDLE=0, WORDGAP=1, SYMBOL_ON=2, INTRA_GAP=3, LETTER_GAP=4;
  reg [2:0] state;
  assign ch_in_ready = (state == IDLE) && !have_char;

  // dot/dash lengths
  function [3:0] sym_len_T(input bit_is_dash);
    sym_len_T = bit_is_dash ? 4'd3 : 4'd1;
  endfunction

  // ---- Optional: SIM DEBUG EXPORTS (handy in wave) ----
  // You can add these to your wave view:
  // synthesis translate_off
  (* mark_debug = "true" *) wire [2:0] dbg_state  = state;
  (* mark_debug = "true" *) wire [3:0] dbg_Tleft  = T_left;
  (* mark_debug = "true" *) wire [3:0] dbg_idx    = idx;
  (* mark_debug = "true" *) wire [3:0] dbg_len    = cur_len;
  (* mark_debug = "true" *) wire [7:0] dbg_bits   = cur_bits;
  // synthesis translate_on

  always @(posedge clk) begin
    if (rst) begin
      state     <= IDLE;
      led       <= 1'b0;
      idx       <= 4'd0;
      T_left    <= 4'd0;
      have_char <= 1'b0;
      is_space  <= 1'b0;
      cur_bits  <= 8'h00;
      cur_len   <= 4'd0;
    end else begin
      // Latch new character once we are ready
      if (ch_in_valid && ch_in_ready) begin
        have_char <= 1'b1;
        cur_bits  <= bits_lut;
        cur_len   <= len_lut;
        is_space  <= is_space_lut;
        idx       <= 4'd0;
      end

      case (state)
        IDLE: begin
          led <= 1'b0;
          if (have_char) begin
            if (is_space) begin
              T_left    <= 4'd7;
              state     <= WORDGAP;
              have_char <= 1'b0;    // consume the space immediately
            end else if (cur_len != 0) begin
              led    <= 1'b1;       // start symbol ON
              T_left <= sym_len_T(cur_bits[7 - idx]);
              state  <= SYMBOL_ON;
              // keep have_char set until letter completes
            end else begin
              have_char <= 1'b0;    // nothing to send
            end
          end
        end

        WORDGAP: if (t1) begin
          if (T_left == 4'd1) begin
            state  <= IDLE;
            T_left <= 4'd0;
          end else begin
            T_left <= T_left - 4'd1;
          end
        end

        SYMBOL_ON: if (t1) begin
          if (T_left == 4'd1) begin
            led    <= 1'b0;         // done with ON
            T_left <= 4'd1;         // intra-symbol gap
            state  <= INTRA_GAP;
          end else begin
            T_left <= T_left - 4'd1;
          end
        end

        INTRA_GAP: if (t1) begin
          if (T_left == 4'd1) begin
            idx <= idx + 4'd1;
            if (idx == cur_len - 1) begin
              // letter done -> letter gap 3T
              T_left    <= 4'd3;
              state     <= LETTER_GAP;
              have_char <= 1'b0;    // allow next char to queue during gap
            end else begin
              led    <= 1'b1;       // next symbol ON
              T_left <= sym_len_T(cur_bits[7 - (idx + 1)]);
              state  <= SYMBOL_ON;
            end
          end else begin
            T_left <= T_left - 4'd1;
          end
        end

        LETTER_GAP: if (t1) begin
          if (T_left == 4'd1) begin
            state  <= IDLE;
            T_left <= 4'd0;
          end else begin
            T_left <= T_left - 4'd1;
          end
        end

        default: state <= IDLE;
      endcase
    end
  end
endmodule

`default_nettype wire
