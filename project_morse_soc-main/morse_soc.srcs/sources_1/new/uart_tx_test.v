`timescale 1ns/1ps
`default_nettype none

module uart_tx_test (
    input  wire       clk,       // 125 MHz from H16
    input  wire       btn,       // BTN0 on D19
    output wire       uart_tx_o, // JB1_P on W14 -> FT232 RXD
    output wire [1:0] led        // LED0, LED1
);
    // UART: 125 MHz / 115200 ≈ 1085
    localparam integer DIV = 1085;

    // === UART TX ===
    reg  [7:0] data = "A";   // send ASCII 'A'
    reg        send = 1'b0;
    wire       ready;

    uart_tx #(.DIV(DIV)) UTX (
        .clk        (clk),
        .rst        (1'b0),      // no reset for this simple test
        .data_in    (data),
        .data_valid (send),
        .data_ready (ready),
        .tx         (uart_tx_o)
    );

    // Edge detect on button (very simple, no debounce)
    reg btn_q = 1'b0;
    always @(posedge clk) begin
        btn_q <= btn;

        // On rising edge of BTN -> send one byte
        if (!btn_q && btn)
            send <= 1'b1;
        else
            send <= 1'b0;
    end

    // === LEDs ===
    // LED0 = live button level
    assign led[0] = btn;

    // LED1 = blink for a short time after we trigger a send
    reg [23:0] blink_cnt = 24'd0;
    reg        blink     = 1'b0;

    always @(posedge clk) begin
        // reload blink timer when we request a send
        if (send) begin
            blink_cnt <= 24'd12_500_000; // ~0.1s at 125 MHz
            blink     <= 1'b1;
        end else if (blink_cnt != 0) begin
            blink_cnt <= blink_cnt - 1'b1;
            if (blink_cnt == 1)
                blink <= 1'b0;
        end
    end

    assign led[1] = blink;

endmodule

`default_nettype wire
