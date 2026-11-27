
module Sensor_Display #(
    parameter integer LM35_SCALE = 330
)(
    input clk,

    // LM35 - VAUX7
    input vauxp7,
    input vauxn7,

    // LDR - VAUX15
    input vauxp15,
    input vauxn15,

    // LCD outputs
    output reg lcd_e,
    output reg lcd_rs,
    output reg [7:0] data
);

// =====================================================
// 1. CLOCK GENERATION
// Board clock = 50 MHz
// XADC clock = 25 MHz
// =====================================================

reg xadc_clk = 0;

always @(posedge clk)
    xadc_clk <= ~xadc_clk;


// =====================================================
// 2. XADC SIGNALS
// =====================================================

wire [15:0] data_adc_wire;
wire ready;
wire enable;

wire [4:0] channel_out;

reg [6:0] addr_in = 7'h17;
reg den = 0;

reg [1:0] adc_state = 0;
reg [4:0] last_channel = 0;

reg [7:0] temp = 0;
reg [7:0] ldr = 0;

wire [11:0] adc_code;

assign adc_code = data_adc_wire[15:4];


// =====================================================
// 3. XADC WIZARD
// VAUX7  = LM35
// VAUX15 = LDR
// =====================================================

xadc_wiz_0 xadc1 (

    .daddr_in(addr_in),
    .den_in(den),
    .di_in(16'b0),
    .dwe_in(1'b0),

    .do_out(data_adc_wire),
    .drdy_out(ready),

    .dclk_in(xadc_clk),

    .vauxp7(vauxp7),
    .vauxn7(vauxn7),

    .vauxp15(vauxp15),
    .vauxn15(vauxn15),

    .vp_in(1'b0),
    .vn_in(1'b0),

    .busy_out(),
    .channel_out(channel_out),
    .eoc_out(enable),
    .eos_out(),
    .alarm_out()

);


// =====================================================
// 4. XADC DATA READING
// =====================================================

always @(posedge xadc_clk) begin

    den <= 0;

    case (adc_state)

        // Wait for ADC conversion

        2'b00: begin

            if (enable) begin

                if (channel_out == 5'h17) begin

                    last_channel <= 5'h17;
                    addr_in <= 7'h17;
                    den <= 1;
                    adc_state <= 2'b01;

                end

                else if (channel_out == 5'h1F) begin

                    last_channel <= 5'h1F;
                    addr_in <= 7'h1F;
                    den <= 1;
                    adc_state <= 2'b01;

                end

            end

        end


        // Wait for DRP data ready

        2'b01: begin

            if (ready) begin

                // LM35 temperature

                if (last_channel == 5'h17) begin

                    temp <=
                    (adc_code * LM35_SCALE) / 4096;

                end

                // LDR light sensor

                else if (last_channel == 5'h1F) begin

                    ldr <= adc_code[11:4];

                end

                adc_state <= 2'b00;

            end

        end


        default: begin

            adc_state <= 2'b00;

        end

    endcase

end


// =====================================================
// 5. CLOCK DOMAIN SYNCHRONIZATION
// Transfer sensor values to 50 MHz LCD clock
// =====================================================

reg [7:0] temp_meta = 0;
reg [7:0] temp_sync = 0;

reg [7:0] ldr_meta = 0;
reg [7:0] ldr_sync = 0;

always @(posedge clk) begin

    temp_meta <= temp;
    temp_sync <= temp_meta;

    ldr_meta <= ldr;
    ldr_sync <= ldr_meta;

end


// =====================================================
// 6. BINARY TO ASCII
// =====================================================

wire [7:0] temp_h;
wire [7:0] temp_t;
wire [7:0] temp_o;

wire [7:0] ldr_h;
wire [7:0] ldr_t;
wire [7:0] ldr_o;

assign temp_h = (temp_sync / 100) + 8'h30;
assign temp_t = ((temp_sync / 10) % 10) + 8'h30;
assign temp_o = (temp_sync % 10) + 8'h30;

assign ldr_h = (ldr_sync / 100) + 8'h30;
assign ldr_t = ((ldr_sync / 10) % 10) + 8'h30;
assign ldr_o = (ldr_sync % 10) + 8'h30;


// =====================================================
// 7. LCD DATA GENERATION
// First line: TEMP: 000 C
// Second line: LIGHT: 000
// =====================================================

reg [5:0] lcd_index = 0;

reg [7:0] lcd_byte;
reg lcd_rs_byte;

always @(*) begin

    lcd_byte = 8'h20;
    lcd_rs_byte = 1'b1;

    case (lcd_index)

        // LCD initialization

        0: begin
            lcd_byte = 8'h38;
            lcd_rs_byte = 0;
        end

        1: begin
            lcd_byte = 8'h0C;
            lcd_rs_byte = 0;
        end

        2: begin
            lcd_byte = 8'h06;
            lcd_rs_byte = 0;
        end

        3: begin
            lcd_byte = 8'h01;
            lcd_rs_byte = 0;
        end

        // First line address

        4: begin
            lcd_byte = 8'h80;
            lcd_rs_byte = 0;
        end

        // TEMP: 000 C

        5:  lcd_byte = "T";
        6:  lcd_byte = "E";
        7:  lcd_byte = "M";
        8:  lcd_byte = "P";
        9:  lcd_byte = ":";
        10: lcd_byte = " ";

        11: lcd_byte = temp_h;
        12: lcd_byte = temp_t;
        13: lcd_byte = temp_o;

        14: lcd_byte = " ";
        15: lcd_byte = "C";
        16: lcd_byte = " ";
        17: lcd_byte = " ";
        18: lcd_byte = " ";
        19: lcd_byte = " ";
        20: lcd_byte = " ";

        // Second line address

        21: begin
            lcd_byte = 8'hC0;
            lcd_rs_byte = 0;
        end

        // LIGHT: 000

        22: lcd_byte = "L";
        23: lcd_byte = "I";
        24: lcd_byte = "G";
        25: lcd_byte = "H";
        26: lcd_byte = "T";
        27: lcd_byte = ":";
        28: lcd_byte = " ";

        29: lcd_byte = ldr_h;
        30: lcd_byte = ldr_t;
        31: lcd_byte = ldr_o;

        32: lcd_byte = " ";
        33: lcd_byte = " ";
        34: lcd_byte = " ";
        35: lcd_byte = " ";
        36: lcd_byte = " ";
        37: lcd_byte = " ";

        default: begin
            lcd_byte = 8'h20;
            lcd_rs_byte = 1;
        end

    endcase

end


// =====================================================
// 8. LCD TIMING CONTROLLER
// 50 MHz clock
// =====================================================

reg [31:0] lcd_counter = 0;

reg [1:0] lcd_phase = 0;

reg lcd_started = 0;

initial begin

    lcd_e = 0;
    lcd_rs = 0;
    data = 0;

end


always @(posedge clk) begin

    if (!lcd_started) begin

        lcd_e <= 0;

        // 20 ms power-up delay

        if (lcd_counter < 1000000) begin

            lcd_counter <= lcd_counter + 1;

        end

        else begin

            lcd_counter <= 0;
            lcd_started <= 1;
            lcd_index <= 0;
            lcd_phase <= 0;

        end

    end

    else begin

        case (lcd_phase)

            // --------------------------------
            // Phase 0: Set LCD data
            // --------------------------------

            2'b00: begin

                lcd_e <= 0;

                data <= lcd_byte;
                lcd_rs <= lcd_rs_byte;

                if (lcd_counter < 2)

                    lcd_counter <= lcd_counter + 1;

                else begin

                    lcd_counter <= 0;
                    lcd_phase <= 2'b01;

                end

            end


            // --------------------------------
            // Phase 1: Enable HIGH
            // --------------------------------

            2'b01: begin

                lcd_e <= 1;

                if (lcd_counter < 100)

                    lcd_counter <= lcd_counter + 1;

                else begin

                    lcd_counter <= 0;
                    lcd_e <= 0;
                    lcd_phase <= 2'b10;

                end

            end


            // --------------------------------
            // Phase 2: LCD execution delay
            // --------------------------------

            2'b10: begin

                lcd_e <= 0;

                // Initialization and clear delays

                if ((lcd_index == 0) ||
                    (lcd_index == 3)) begin

                    if (lcd_counter < 200000)

                        lcd_counter <= lcd_counter + 1;

                    else begin

                        lcd_counter <= 0;
                        lcd_phase <= 2'b11;

                    end

                end

                // Normal LCD delay

                else begin

                    if (lcd_counter < 5000)

                        lcd_counter <= lcd_counter + 1;

                    else begin

                        lcd_counter <= 0;
                        lcd_phase <= 2'b11;

                    end

                end

            end


            // --------------------------------
            // Phase 3: Next LCD character
            // --------------------------------

            2'b11: begin

                lcd_e <= 0;

                lcd_counter <= 0;
                lcd_phase <= 0;

                if (lcd_index < 37)

                    lcd_index <= lcd_index + 1;

                else

                    // Refresh display

                    lcd_index <= 4;

            end


            default: begin

                lcd_phase <= 0;
                lcd_counter <= 0;
                lcd_e <= 0;

            end

        endcase

    end

end

endmodule
