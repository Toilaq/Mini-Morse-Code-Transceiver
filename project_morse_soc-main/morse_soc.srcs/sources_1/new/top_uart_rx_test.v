`timescale 1ns/1ps
`default_nettype none

module top_uart_rx_test (
    input  wire clk,
    input  wire uart_rx_i,
    output wire [1:0] led
);

    // Use only raw RX pin
    assign led[0] = uart_rx_i;     // LED0 = UART RX level (high=idle)
    assign led[1] = ~uart_rx_i;    // LED1 = inverse

endmodule

`default_nettype wire
