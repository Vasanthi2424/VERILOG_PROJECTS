`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Learn FPGA 19: turns the ESP8266 Wi-Fi module into a tiny web server
// EDGE Spartan 7 / EDGE Artix 7 - Invent Logics - allaboutfpga.com
//
// The FPGA talks to the ESP8266-12F with "AT commands" over a UART (115200 baud,
// 8 data bits, no parity, 1 stop bit). It follows a script:
//
//   once:   AT+RST                          restart the module
//           AT+CWMODE=2                     be a Wi-Fi access point
//           AT+CWSAP="EDGE-FPGA","12345678",5,3   network name, password, channel 5, WPA2
//           AT+CIPMUX=1                     allow several connections
//           AT+CIPSERVER=1,80               web server on port 80
//   repeat: AT+CIPSEND=0,<length>           send a page to connection 0 ...
//           HTTP/1.1 200 OK ... <html> ...  ... the page
//           AT+CIPCLOSE=0                   close the connection
//           (the same again for connection 1)
//
// A phone joins the "EDGE-FPGA" Wi-Fi and opens http://192.168.4.1 . The FPGA
// does not read the module's replies; it just waits long enough after each
// command. If no phone is connected, AT+CIPSEND fails harmlessly and the script
// tries again a moment later.
//
// Script codes inside the text:  WAIT_100MS(n) = wait n x 100 ms,  LOOP_HERE
// marks where to repeat from,  REPEAT jumps back there.
//////////////////////////////////////////////////////////////////////////////////
 
module esp8266_hello #(
    parameter CLK_HZ   = 50_000_000,
    parameter BAUD     = 115200,
    parameter SIM_FAST = 0                     // 1: 100 ms waits become 10 us (simulation only)
) (
    input  clk,
    output tx                                  // to the ESP8266 RXD pin
);
 
    localparam [15:0] CRLF      = {8'd13, 8'd10};
    localparam [7:0]  QUOTE     = 8'h22;       // the " character
    localparam [7:0]  LOOP_HERE = 8'd3;
    localparam [7:0]  REPEAT    = 8'd2;
 
    function [15:0] WAIT_100MS;
        input [7:0] n;
        WAIT_100MS = {8'd1, n};
    endfunction
 
    // number of characters in a text
    function integer text_length;
        input [8*2048-1:0] s;                  // the text, padded with zeros on the left
        integer k;
        begin
            text_length = 0;
            for (k = 0; k < 2048; k = k + 1)
                if (s[8*k +: 8] != 8'h00)
                    text_length = k + 1;
        end
    endfunction
 
    // whole number (100 to 999) to text, e.g. 254 -> "254"
    function [23:0] dec3;
        input integer n;
        reg [7:0] h, t, o;
        begin
            h = 48 + n / 100;
            t = 48 + (n / 10) % 10;
            o = 48 + n % 10;
            dec3 = {h, t, o};
        end
    endfunction
 
    // the web page
    localparam PAGE = {
        "HTTP/1.1 200 OK", CRLF,
        "Content-Type: text/html", CRLF,
        "Connection: close", CRLF, CRLF,
        "<html><head><meta name=", QUOTE, "viewport", QUOTE, " content=", QUOTE, "width=device-width", QUOTE, ">",
        "</head>",
        "<body style=", QUOTE, "font-family:sans-serif;text-align:center", QUOTE, ">",
        "<h1>Hello from EDGE FPGA</h1>",
        "<p>This page comes from the FPGA, through the ESP8266 Wi-Fi module.</p>",
        "</body></html>" };
    localparam PAGE_LEN = text_length(PAGE);
 
    // send the page to one connection, then close it.
    // Phone browsers often open two connections, so the script answers both.
    localparam SERVE_0 = { "AT+CIPSEND=0,", dec3(PAGE_LEN), CRLF, WAIT_100MS(1),
                           PAGE, WAIT_100MS(5),
                           "AT+CIPCLOSE=0", CRLF, WAIT_100MS(5) };
    localparam SERVE_1 = { "AT+CIPSEND=1,", dec3(PAGE_LEN), CRLF, WAIT_100MS(1),
                           PAGE, WAIT_100MS(5),
                           "AT+CIPCLOSE=1", CRLF, WAIT_100MS(5) };
 
    localparam SCRIPT = {
        "AT+RST", CRLF, WAIT_100MS(30),
        "AT+CWMODE=2", CRLF, WAIT_100MS(10),
        "AT+CWSAP=", QUOTE, "EDGE-FPGA", QUOTE, ",", QUOTE, "12345678", QUOTE, ",5,3", CRLF, WAIT_100MS(30),
        "AT+CIPMUX=1", CRLF, WAIT_100MS(10),
        "AT+CIPSERVER=1,80", CRLF, WAIT_100MS(10),
        LOOP_HERE,
        SERVE_0,                               // answer connection 0 ...
        SERVE_1,                               // ... and connection 1
        REPEAT };
    localparam ROM_LEN = text_length(SCRIPT);
 
    // the script as a table of bytes (one ROM in the FPGA)
    reg [7:0] ROM [1:ROM_LEN];
    integer k;
    initial
        for (k = 1; k <= ROM_LEN; k = k + 1)
            ROM[k] = SCRIPT[8 * (ROM_LEN - k) +: 8];
 
    localparam BIT_CLKS = CLK_HZ / BAUD;       // 434 clocks per bit at 115200 baud
    localparam T100     = SIM_FAST ? CLK_HZ / 100_000      // 10 us
                                   : CLK_HZ / 10;          // 100 ms
    localparam T_MAX    = (T100 > BIT_CLKS) ? T100 : BIT_CLKS;
 
    localparam FETCH = 2'd0, SEND_BITS = 2'd1, WAITING = 2'd2;
    reg [1:0]                        state      = WAITING;
    reg [$clog2(ROM_LEN + 2) - 1:0]  pos        = 1;       // where we are in the script
    reg [$clog2(ROM_LEN + 2) - 1:0]  loop_start = 1;
    reg [$clog2(T_MAX + 1) - 1:0]    timer      = 0;
    reg [7:0]                        ticks_left = 8'd10;   // start after 1 s (module power-up)
    reg [3:0]                        bit_no     = 4'd0;
    reg [9:0]                        frame      = 10'b1111111111;
    reg                              tx_i       = 1'b1;
    wire [7:0]                       c;
 
    assign c = ROM[pos];                       // the script character at pos
 
    always @(posedge clk) begin
        case (state)
 
            FETCH: begin                       // look at the next script character
                if (c == 8'd1) begin           // WAIT_100MS(n)
                    ticks_left <= ROM[pos + 1];
                    timer      <= 0;
                    pos        <= pos + 2'd2;
                    state      <= WAITING;
                end else if (c == 8'd2) begin  // REPEAT
                    pos <= loop_start;
                end else if (c == 8'd3) begin  // LOOP_HERE
                    loop_start <= pos + 1'b1;
                    pos        <= pos + 1'b1;
                end else begin                 // a character to send
                    frame  <= {1'b1, ROM[pos], 1'b0};   // stop bit, data, start bit
                    bit_no <= 4'd0;
                    timer  <= 0;
                    pos    <= pos + 1'b1;
                    state  <= SEND_BITS;
                end
            end
 
            SEND_BITS: begin
                tx_i <= frame[bit_no];
                if (timer == BIT_CLKS - 1) begin
                    timer <= 0;
                    if (bit_no == 4'd9)
                        state <= FETCH;
                    else
                        bit_no <= bit_no + 1'b1;
                end else begin
                    timer <= timer + 1'b1;
                end
            end
 
            WAITING: begin                     // count 100 ms steps
                tx_i <= 1'b1;
                if (ticks_left == 8'd0) begin
                    state <= FETCH;
                end else if (timer == T100 - 1) begin
                    timer      <= 0;
                    ticks_left <= ticks_left - 1'b1;
                end else begin
                    timer <= timer + 1'b1;
                end
            end
 
            default: state <= WAITING;
        endcase
    end
 
    assign tx = tx_i;
 
endmodule
