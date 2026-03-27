`timescale 1ns/1ps
`default_nettype none

module top_button_test (
    input  wire clk,      // 125 MHz SYSCLK on H16
    input  wire btn_raw,  // BTN0 on D19
    output wire [1:0] led // LED0, LED1
);

    // Just mirror the *raw* button
    assign led[0] = btn_raw;    // LED0 = same as button
    assign led[1] = ~btn_raw;   // LED1 = inverted

endmodule

`default_nettype wire
