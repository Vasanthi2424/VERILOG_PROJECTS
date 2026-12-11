## wifi_hello on the EDGE Artix 7 (XC7A35T)

## Clock
set_property PACKAGE_PIN N11 [get_ports {clk}];     # 50 MHz
create_clock -period 20.000 -name sys_clk [get_ports { clk }]

## USB-UART transmit (to the PC)
set_property PACKAGE_PIN C4  [get_ports {uart_tx}]; # USB-UART TX (to PC)

## Wi-Fi ESP8266 module: FPGA to module RXD
set_property PACKAGE_PIN J15 [get_ports {wifi_tx}]; # Wi-Fi module RX

## Wi-Fi ESP8266 module: module TXD to FPGA
set_property PACKAGE_PIN G16 [get_ports {wifi_rx}]; # Wi-Fi module TX

## All the pins above are 3.3 V I/O
set_property IOSTANDARD LVCMOS33 [get_ports {clk uart_tx wifi_tx wifi_rx}]
