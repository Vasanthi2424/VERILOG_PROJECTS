## bcd16_7seg on the EDGE Artix 7 (XC7A35T)

## Slide switches
set_property PACKAGE_PIN M6  [get_ports {sw[15]}];           # SW18
set_property PACKAGE_PIN P8  [get_ports {sw[14]}];           # SW16
set_property PACKAGE_PIN T7  [get_ports {sw[13]}];           # SW14
set_property PACKAGE_PIN N6  [get_ports {sw[12]}];           # SW17
set_property PACKAGE_PIN R8  [get_ports {sw[11]}];           # SW15
set_property PACKAGE_PIN T8  [get_ports {sw[10]}];           # SW13
set_property PACKAGE_PIN P4  [get_ports {sw[9]}];            # SW12
set_property PACKAGE_PIN P1  [get_ports {sw[8]}];            # SW11
set_property PACKAGE_PIN N1  [get_ports {sw[7]}];            # SW10
set_property PACKAGE_PIN N2  [get_ports {sw[6]}];            # SW9
set_property PACKAGE_PIN N3  [get_ports {sw[5]}];            # SW8
set_property PACKAGE_PIN M1  [get_ports {sw[4]}];            # SW7
set_property PACKAGE_PIN M2  [get_ports {sw[3]}];            # SW6
set_property PACKAGE_PIN M4  [get_ports {sw[2]}];            # SW5
set_property PACKAGE_PIN L4  [get_ports {sw[1]}];            # SW4
set_property PACKAGE_PIN L5  [get_ports {sw[0]}];            # SW3

## Clock
set_property PACKAGE_PIN N11 [get_ports {clk}];              # 50 MHz
create_clock -period 20.000 -name sys_clk [get_ports { clk }]

## 7-segment display: segments (on when low)
set_property PACKAGE_PIN G2  [get_ports {Seven_Segment[7]}]; # segment A
set_property PACKAGE_PIN G1  [get_ports {Seven_Segment[6]}]; # segment B
set_property PACKAGE_PIN H5  [get_ports {Seven_Segment[5]}]; # segment C
set_property PACKAGE_PIN H4  [get_ports {Seven_Segment[4]}]; # segment D
set_property PACKAGE_PIN J5  [get_ports {Seven_Segment[3]}]; # segment E
set_property PACKAGE_PIN J4  [get_ports {Seven_Segment[2]}]; # segment F
set_property PACKAGE_PIN H2  [get_ports {Seven_Segment[1]}]; # segment G
set_property PACKAGE_PIN H1  [get_ports {Seven_Segment[0]}]; # segment DP

## 7-segment display: digit enables (on when high)
set_property PACKAGE_PIN G4  [get_ports {digit[3]}];         # digit 4 (right)
set_property PACKAGE_PIN G5  [get_ports {digit[2]}];         # digit 3
set_property PACKAGE_PIN E1  [get_ports {digit[1]}];         # digit 2
set_property PACKAGE_PIN F2  [get_ports {digit[0]}];         # digit 1 (left)

## All the pins above are 3.3 V I/O
set_property IOSTANDARD LVCMOS33 [get_ports {sw[*] clk Seven_Segment[*] digit[*]}]
