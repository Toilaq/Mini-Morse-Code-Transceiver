// transceiver_top.v  -- Full Mini Morse Transceiver (Arty Z7-20, PL @125 MHz)
`timescale 1ns/1ps
`default_nettype none

module transceiver_top (
    input  wire        clk,
    input  wire        rst_n,       // BTN1 (active-low via pullup)
    input  wire        btn_raw,     // BTN0 user Morse input
    input  wire        uart_rx_i,   // FT232 TX → FPGA RX
    output wire        uart_tx_o,   // FT232 RX ← FPGA TX
    output wire [1:0]  led          // led[0] = Morse out, led[1] = button monitor
);

    // ============================================
    // RESET
    // ============================================
    wire rst = ~rst_n;

    // ============================================
    // CLOCK + BAUD
    // ============================================
    localparam integer CLK_HZ   = 125_000_000;
    localparam integer BAUD     = 115200;
    localparam integer UART_DIV = (CLK_HZ + BAUD/2) / BAUD;

    // ============================================
    // TIMING T = 120ms
    // ============================================
    wire tick_1ms;
    wire tick_T;

`ifdef SIM_FAST_T
    reg [15:0] T_ms = 16'd10;
`else
    reg [15:0] T_ms = 16'd120;
`endif

    clk_div #(.CLK_HZ(CLK_HZ)) UDIV (
        .clk(clk),
        .rst(rst),
        .tick_1ms(tick_1ms)
    );

    morse_timing UT (
        .clk(clk),
        .rst(rst),
        .tick_1ms(tick_1ms),
        .T_ms(T_ms),
        .tick_T(tick_T)
    );

    // ============================================
    // BUTTON → DEBOUNCE → CLASSIFIER → DECODER
    // ============================================
    wire btn_db;

    debounce_simple UDB (
        .clk(clk),
        .rst(rst),
        .din(btn_raw),
        .dout(btn_db)
    );

    // LED1 = clean (debounced) button
    assign led[1] = btn_db;

    wire tok_dot, tok_dash, tok_l_end, tok_w_end, tok_err;

    morse_classifier UCLS (
        .clk(clk),
        .rst(rst),
        .tick_T(tick_T),
        .btn(btn_db),
        .tok_dot(tok_dot),
        .tok_dash(tok_dash),
        .tok_l_end(tok_l_end),
        .tok_w_end(tok_w_end),
        .tok_err(tok_err)
    );

    wire       dec_valid;
    wire [7:0] dec_ch;

    morse_decoder UDEC (
        .clk(clk),
        .rst(rst),
        .tok_dot(tok_dot),
        .tok_dash(tok_dash),
        .tok_l_end(tok_l_end),
        .tok_w_end(tok_w_end),
        .tok_err(tok_err),
        .ch_valid(dec_valid),
        .ch_out(dec_ch)
    );

    // ============================================
    // UART TX (decoder → PC)
    // ============================================
    reg        tx_valid;
    reg  [7:0] tx_data;
    wire       tx_ready;

    uart_tx #(.DIV(UART_DIV)) UTX (
        .clk(clk),
        .rst(rst),
        .data_in(tx_data),
        .data_valid(tx_valid),
        .data_ready(tx_ready),
        .tx(uart_tx_o)
    );

    always @(posedge clk) begin
        if (rst) begin
            tx_valid <= 1'b0;
            tx_data  <= 8'h00;
        end else begin
            tx_valid <= 1'b0;     // pulse style
            if (dec_valid && tx_ready) begin
                tx_data  <= dec_ch;
                tx_valid <= 1'b1;
            end
        end
    end

    // ============================================
    // UART RX (PC → FIFO → Encoder → LED0)
    // ============================================
    wire [7:0] rx_byte;
    wire       rx_valid;
    wire       rx_busy;

    uart_rx #(.DIV(UART_DIV)) URX (
        .clk(clk),
        .rst(rst),
        .rx(uart_rx_i),
        .data_out(rx_byte),
        .data_valid(rx_valid),
        .busy(rx_busy)
    );

    // -------- FIFO --------
    wire       q_empty;
    wire [7:0] q_dout;
    reg        q_rd_en;

    fifo_simple #(32) UQ (
        .clk   (clk),
        .rst   (rst),
        .wr_en (rx_valid),
        .din   (rx_byte),
        .rd_en (q_rd_en),
        .dout  (q_dout),
        .empty (q_empty),
        .full  ()
    );
    
    // ============================================
    // FIXED HANDSHAKE SHIM 
    // ============================================
    reg  [7:0] enc_ch;
    reg        enc_valid_reg;
    wire       enc_valid = enc_valid_reg;
    wire       enc_ready;

    localparam [1:0]
        S_IDLE      = 2'd0,
        S_POP       = 2'd1,
        S_WAIT_DATA = 2'd2,
        S_SEND      = 2'd3;

    reg [1:0] enc_state;

    always @(posedge clk) begin
        if (rst) begin
            enc_state     <= S_IDLE;
            q_rd_en       <= 1'b0;
            enc_ch        <= 8'h00;
            enc_valid_reg <= 1'b0;
        end else begin
            // defaults
            q_rd_en       <= 1'b0;
            enc_valid_reg <= 1'b0;

            case (enc_state)
                S_IDLE: begin
                    if (!q_empty) begin
                        // request a pop; q_dout will update *after* this clock
                        q_rd_en   <= 1'b1;
                        enc_state <= S_POP;
                    end
                end

                S_POP: begin
                    // one cycle after rd_en: q_dout now holds the popped byte
                    enc_state <= S_WAIT_DATA;
                end

                S_WAIT_DATA: begin
                    // wait until encoder is ready to accept a new char
                    if (enc_ready) begin
                        enc_ch        <= q_dout; // capture correct, fresh byte
                        enc_valid_reg <= 1'b1;   // 1-cycle valid pulse
                        enc_state     <= S_IDLE;
                    end
                end

                default: enc_state <= S_IDLE;
            endcase
        end
    end

    // ============================================
    // MORSE ENCODER → LED0
    // ============================================
    wire led_morse;

    morse_encoder UENC (
        .clk        (clk),
        .rst        (rst),
        .tick_T     (tick_T),
        .ch_in      (enc_ch),
        .ch_in_valid(enc_valid),
        .ch_in_ready(enc_ready),
        .led        (led_morse)
    );

    assign led[0] = led_morse;

endmodule

`default_nettype wire
