`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Learn FPGA 19: Wi-Fi communication with a phone - "Hello" web page
// EDGE Spartan 7 / EDGE Artix 7 - Invent Logics - allaboutfpga.com
//
// The FPGA sets up the ESP8266-12F module as a Wi-Fi access point called
// EDGE-FPGA (password 12345678) with a small web page. Join it from a phone and
// open http://192.168.4.1 .
//
// Everything the module answers (it repeats each command, then "OK", and shows
// when a phone connects) is passed straight to the USB-UART, so you can follow
// the conversation in PuTTY or Tera Term at 115200 baud.
//////////////////////////////////////////////////////////////////////////////////
 
module wifi_hello #(
    parameter SIM_FAST = 0                     // leave 0 for the board
) (
    input  clk,                                // 50 MHz
    input  wifi_rx,                            // from the ESP8266 TXD pin
    output wifi_tx,                            // to the ESP8266 RXD pin
    output uart_tx                             // to the USB-UART (PC)
);
 
    esp8266_hello #(.SIM_FAST(SIM_FAST)) web ( .clk(clk), .tx(wifi_tx) );
 
    assign uart_tx = wifi_rx;                  // module replies -> PC
 
endmodule
