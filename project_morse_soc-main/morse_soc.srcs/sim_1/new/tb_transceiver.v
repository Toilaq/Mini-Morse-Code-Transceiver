`timescale 1ns/1ps
`default_nettype none

module tb_transceiver;
  // 100 MHz clock, active-low reset to the DUT (rst_n)
  reg clk = 0; always #5 clk = ~clk;
  reg rst_n = 0;

  // DUT IOs
  reg  btn_raw   = 1'b0;
  reg  uart_rx_i = 1'b1;    // UART idle = high
  wire uart_tx_o;
  wire led_o;

  transceiver_top DUT (
    .clk      (clk),
    .rst_n    (rst_n),
    .btn_raw  (btn_raw),
    .uart_rx_i(uart_rx_i),
    .uart_tx_o(uart_tx_o),
    .led_o    (led_o)
  );

  // -------- Use the SAME divider as the DUT --------
  localparam integer UART_DIV = 868;  // 100MHz / 115200

  // Bit-banged UART driver into uart_rx_i
  task send_uart_byte(input [7:0] b);
    integer i;
    begin
      uart_rx_i <= 1'b0;                  // start
      repeat (UART_DIV) @(posedge clk);
      for (i=0; i<8; i=i+1) begin
        uart_rx_i <= b[i];                // LSB first
        repeat (UART_DIV) @(posedge clk);
      end
      uart_rx_i <= 1'b1;                  // stop
      repeat (UART_DIV) @(posedge clk);
      repeat (UART_DIV/4) @(posedge clk); // small gap
    end
  endtask

  // (Optional) very rough TX activity sampler
  reg [9:0] rxshift = 10'h3FF;
  integer samp = 0;
  always @(posedge clk) begin
    if (uart_tx_o == 1'b0 && rxshift == 10'h3FF) begin
      samp    <= UART_DIV/2;  // sample mid-bit
      rxshift <= 10'b0;
    end else if (rxshift != 10'h3FF) begin
      if (samp == 0) begin
        rxshift <= {uart_tx_o, rxshift[9:1]};
        samp    <= UART_DIV-1;
        if (rxshift[9]) begin
          $display("%0t ns : TX activity (rough char)", $time);
          rxshift <= 10'h3FF;
        end
      end else begin
        samp <= samp - 1;
      end
    end
  end

  // ---------------- Stimulus ----------------
  initial begin
    // hold reset for a few cycles
    repeat (10) @(negedge clk);
    rst_n <= 1'b1;

    // for simulation, speed up dot-time to 10 ms
    DUT.T_ms = 16'd10;

    // give the DUT a moment after reset
    repeat (2000) @(posedge clk);  // ~20 us

    // send "SOS "
    send_uart_byte("S");
    send_uart_byte("O");
    send_uart_byte("S");
    send_uart_byte(" ");

    // let the encoder blink a while (with T_ms=10 ms)
    repeat (1500) @(posedge DUT.tick_1ms);

    $finish;
  end
endmodule
`default_nettype wire
