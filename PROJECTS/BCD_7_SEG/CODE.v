`timescale 1ns / 1ps
 
module bcd16_7seg (
    input             clk,
    input      [15:0] sw,
    output reg [3:0]  digit = 4'b0000,
    output reg [7:0]  Seven_Segment
);
 
reg [3:0]  bcd           = 4'd0;
reg [15:0] refresh_count = 16'd0;     // 0 to 50000
reg [1:0]  digit_count   = 2'b00;
 
always @(*) begin
    case (bcd)
        4'b0000: Seven_Segment = 8'b00000011; // 0
        4'b0001: Seven_Segment = 8'b10011111; // 1
        4'b0010: Seven_Segment = 8'b00100101; // 2
        4'b0011: Seven_Segment = 8'b00001101; // 3
        4'b0100: Seven_Segment = 8'b10011001; // 4
        4'b0101: Seven_Segment = 8'b01001001; // 5
        4'b0110: Seven_Segment = 8'b01000001; // 6
        4'b0111: Seven_Segment = 8'b00011111; // 7
        4'b1000: Seven_Segment = 8'b00000001; // 8
        4'b1001: Seven_Segment = 8'b00001001; // 9
        default: Seven_Segment = 8'b11111111; // null
    endcase
end
 
always @(posedge clk) begin
    refresh_count <= refresh_count + 1'b1;
    if (refresh_count == 16'd50000) begin
        refresh_count <= 16'd0;
        digit_count   <= digit_count + 1'b1;
        case (digit_count)
            2'b00: begin
                digit <= 4'b0001;
                bcd   <= sw[15:12];
            end
            2'b01: begin
                digit <= 4'b0010;
                bcd   <= sw[11:8];
            end
            2'b10: begin
                digit <= 4'b0100;
                bcd   <= sw[7:4];
            end
            2'b11: begin
                digit <= 4'b1000;
                bcd   <= sw[3:0];
            end
            default:
                digit <= 4'b0000;
        endcase
    end
end
 
endmodule
