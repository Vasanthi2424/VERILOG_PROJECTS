## 50 MHz onboard clock
set_property -dict { PACKAGE_PIN N11 IOSTANDARD LVCMOS33 } [get_ports clk]
create_clock -period 20.000 [get_ports clk]

## LM35 - VAUX7
set_property -dict { PACKAGE_PIN C1 IOSTANDARD LVCMOS33 } [get_ports vauxp7]
set_property -dict { PACKAGE_PIN B1 IOSTANDARD LVCMOS33 } [get_ports vauxn7]

## LDR - VAUX15
set_property -dict { PACKAGE_PIN E2 IOSTANDARD LVCMOS33 } [get_ports vauxp15]
set_property -dict { PACKAGE_PIN D1 IOSTANDARD LVCMOS33 } [get_ports vauxn15]

## EDGE ARTIX 7 - LCD CONNECTIONS

## LCD DATA
set_property -dict { PACKAGE_PIN T4 IOSTANDARD LVCMOS33 } [get_ports {data[0]}]
set_property -dict { PACKAGE_PIN T2 IOSTANDARD LVCMOS33 } [get_ports {data[1]}]
set_property -dict { PACKAGE_PIN R3 IOSTANDARD LVCMOS33 } [get_ports {data[2]}]
set_property -dict { PACKAGE_PIN R1 IOSTANDARD LVCMOS33 } [get_ports {data[3]}]
set_property -dict { PACKAGE_PIN R2 IOSTANDARD LVCMOS33 } [get_ports {data[4]}]
set_property -dict { PACKAGE_PIN N4 IOSTANDARD LVCMOS33 } [get_ports {data[5]}]
set_property -dict { PACKAGE_PIN M5 IOSTANDARD LVCMOS33 } [get_ports {data[6]}]
set_property -dict { PACKAGE_PIN P3 IOSTANDARD LVCMOS33 } [get_ports {data[7]}]

## LCD CONTROL
set_property -dict { PACKAGE_PIN T3 IOSTANDARD LVCMOS33 } [get_ports lcd_e]
set_property -dict { PACKAGE_PIN P5 IOSTANDARD LVCMOS33 } [get_ports lcd_rs]
