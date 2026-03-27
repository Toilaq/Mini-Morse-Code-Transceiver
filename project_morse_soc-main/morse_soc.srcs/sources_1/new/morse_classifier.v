// morse_classifier.v  (single-driver off_T; tick_T pulse; synced button)
`default_nettype none
module morse_classifier (
  input  wire clk,
  input  wire rst,
  input  wire tick_T,      // one tick per T unit (dot = 1T)
  input  wire btn,         // debounced button


  output reg  tok_dot,     // 1-cycle pulses
  output reg  tok_dash,
  output reg  tok_l_end,
  output reg  tok_w_end,
  output reg  tok_err
);
  // Tunables (in T units)
  localparam integer DOT_MIN  = 1;   // >=1T and <3T  => dot
  localparam integer DASH_MIN = 3;   // >=3T         => dash
  localparam integer L_GAP    = 3;   // >=3T release => letter end
  localparam integer W_GAP    = 7;   // >=7T release => word end
  localparam integer HOLD_MAX = 9;   // optional: too long press => error

  // ---- 2-FF sync and edge detect in clk domain ----
  reg btn_d1, btn_d2;
  always @(posedge clk) begin
    if (rst) begin
      btn_d1 <= 1'b0;
      btn_d2 <= 1'b0;
    end else begin
      btn_d1 <= btn;
      btn_d2 <= btn_d1;
    end
  end
  wire btn_s    = btn_d2;
  wire btn_rise =  btn_d1 & ~btn_d2;
  wire btn_fall = ~btn_d1 &  btn_d2;

  // ---- make tick_T a 1-cycle strobe ----
  reg tick_T_q;
  always @(posedge clk) begin
    if (rst) tick_T_q <= 1'b0;
    else     tick_T_q <= tick_T;
  end
  wire tick_T_pulse = tick_T & ~tick_T_q;

  // ---- Counters (single driver for off_T) ----
  reg [7:0] press_T, off_T;
  reg       off_T_clr;  // request from token block to clear off_T

  always @(posedge clk) begin
    if (rst) begin
      press_T <= 8'd0;
      off_T   <= 8'd0;
    end else begin
      if (tick_T_pulse) begin
        if (btn_s) begin
          press_T <= press_T + 8'd1;
          off_T   <= 8'd0;        // while pressed, gap counter stays 0
        end else begin
          off_T   <= off_T + 8'd1;  // accumulate gap while released
        end
      end

      if (btn_rise) press_T <= 8'd0;   // start fresh at press

      // *** single place that writes off_T to zero ***
      if (off_T_clr) off_T <= 8'd0;
    end
  end

  // ---- One-cycle token generator ----
  always @(posedge clk) begin
    if (rst) begin
      tok_dot   <= 1'b0;
      tok_dash  <= 1'b0;
      tok_l_end <= 1'b0;
      tok_w_end <= 1'b0;
      tok_err   <= 1'b0;
      off_T_clr <= 1'b0;
    end else begin
      // defaults
      tok_dot   <= 1'b0;
      tok_dash  <= 1'b0;
      tok_l_end <= 1'b0;
      tok_w_end <= 1'b0;
      tok_err   <= 1'b0;
      off_T_clr <= 1'b0;

      // Classify a symbol at the FALL edge using accumulated press_T
      if (btn_fall) begin
        if (press_T >= DASH_MIN)       tok_dash <= 1'b1;
        else if (press_T >= DOT_MIN)   tok_dot  <= 1'b1;
        else                           tok_err  <= 1'b1;   // too short
      end

      // Gaps when released (use off_T). Request counter clear via off_T_clr.
      if (!btn_s) begin
        if (off_T >= W_GAP) begin
          tok_w_end <= 1'b1;
          off_T_clr <= 1'b1;
        end else if (off_T >= L_GAP) begin
          tok_l_end <= 1'b1;
          off_T_clr <= 1'b1;
        end
      end

      // Optional: long-hold error
      // if (btn_s && press_T >= HOLD_MAX) begin
      //   tok_err  <= 1'b1;
      //   press_T  <= 8'd0;
      // end
    end
  end
endmodule
`default_nettype wire
