`timescale 1ns / 1ps

module calculator_top (
    input  [3:0] X,          // SW3 - SW0
    input  [3:0] Y,          // SW7 - SW4
    input  [1:0] op_sel,     // SW15 - SW14
    output [11:0] bcd_out,   // LED11 - LED0 (BCD Hundreds, Tens, Ones)
    output is_negative,      // LED13
    output carry_out,        // LED14
    output overflow          // LED15
);

    wire [7:0] raw_result;
    wire raw_cout, raw_ovf;
    reg  [7:0] mag_result;
    reg  neg_flag;

    // 1. Instantiate the simple_calc core
    // Ensure these port names match your simple_calc module definition
    simple_calc calc_inst (
        .x(X),
        .y(Y),
        .op_sel(op_sel),
        .result(raw_result),
        .carry_out(raw_cout),
        .overflow(raw_ovf)
    );

always @(*) begin
        if (op_sel == 2'b01 && raw_result[3] == 1'b1) begin
            // Subtraction negative case
            mag_result = {4'b0000, (~raw_result[3:0] + 1'b1)};
            neg_flag   = 1'b1;
        end else if (op_sel == 2'b00) begin
            // Addition: attach carry_out as bit 4 to capture values 16-30
            mag_result = {3'b000, raw_cout, raw_result[3:0]};
            neg_flag   = 1'b0;
        end else begin
            // Multiplication: raw_result is already full 8-bit
            mag_result = raw_result;
            neg_flag   = 1'b0;
        end
    end
    // 3. Convert magnitude to 12-bit BCD (3 digits: Hundreds, Tens, Ones)
    bin2bcd converter (
        .bin(mag_result),
        .bcd(bcd_out)
    );

    // 4. Map status signals to outputs
    assign is_negative = neg_flag;
    assign carry_out   = raw_cout;
    assign overflow    = raw_ovf;

endmodule