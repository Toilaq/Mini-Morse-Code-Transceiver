# FPGA Mini Morse-Code Transceiver (Pure RTL)

**Project:** Logic Design / Digital System Design
**Hardware:** Digilent Arty Z7-20 (Xilinx Zynq-7000)
**Language:** Verilog HDL
**Clock Speed:** 125 MHz

## 1. Overview
Dự án này thực hiện một hệ thống thu phát mã Morse hai chiều hoàn chỉnh (Full-duplex Morse Transceiver) trên nền tảng FPGA Arty Z7. Hệ thống hoạt động hoàn toàn dựa trên logic phần cứng (RTL - Register Transfer Level), không sử dụng CPU (Soft-core), nhằm tối ưu hóa tài nguyên và đảm bảo tính thời gian thực.

Hệ thống bao gồm:
- **Input:** Nút nhấn -> Giải mã độ dài -> ASCII -> UART.
- **Output:** PC gửi ASCII -> UART -> Mã hóa -> LED nhấp nháy.

## 2. File Description
| File Name | Chức năng |
| :--- | :--- |
| `transceiver_top.v` | Top-module kết nối hệ thống. |
| `clk_div.v` | Bộ chia xung 125MHz -> 1ms. |
| `morse_timing.v` | Tạo nhịp đếm T (đơn vị Morse). |
| `debounce_simple.v` | Chống rung nút nhấn. |
| `morse_classifier.v` | Phân loại Dot/Dash/Gap. |
| `morse_decoder.v` | Dịch Dot/Dash sang ASCII. |
| `morse_encoder.v` | Mã hóa ASCII sang tín hiệu LED. |
| `morse_rom.v` | Bảng tra mã Morse. |
| `fifo_simple.v` | Bộ nhớ đệm dữ liệu UART. |
| `uart_rx.v`, `uart_tx.v`| Giao tiếp UART với máy tính. |

## 3. How to Run
1. Tạo project mới trong Vivado.
2. Add các file source `.v`.
3. Add file constraints `.xdc` cho board Arty Z7.
4. Generate Bitstream và nạp xuống board.
5. Mở Terminal (115200 baud) để truyền nhận dữ liệu.

---
*HUYNH VY QUOC Project - HCMUT*