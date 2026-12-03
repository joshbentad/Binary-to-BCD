`timescale 1ns / 1ps

module bin2bcd (
    input  [7:0] bin,
    output [11:0] bcd
);
    // Intermediate wires for interconnecting the Add-3 blocks
    wire [3:0] w1, w2, w3, w4, w5, w6, w7;

    // Row 1 (Leftmost)
    add_3 m1 (.A({1'b0, bin[7:5]}), .S(w1));

    // Row 2
    add_3 m2 (.A({w1[2:0], bin[4]}), .S(w2));

    // Row 3
    add_3 m3 (.A({w2[2:0], bin[3]}), .S(w3));
    add_3 m4 (.A({1'b0, w1[3], w2[3], w3[3]}), .S(w4));

    // Row 4
    add_3 m5 (.A({w3[2:0], bin[2]}), .S(w5));
    add_3 m6 (.A({w4[2:0], w5[3]}), .S(w6));

    // Row 5 (Rightmost)
    add_3 m7 (.A({w5[2:0], bin[1]}), .S(w7));

    // Map outputs according to Figure 1
    // Hundreds digit [11:8]
    assign bcd[11] = 1'b0;
    assign bcd[10] = 1'b0;
    assign bcd[9]  = w4[3];
    assign bcd[8]  = w6[3];

    // Tens digit [7:4]
    assign bcd[7:4] = {w6[2:0], w7[3]};

    // Ones digit [3:0]
    assign bcd[3:0] = {w7[2:0], bin[0]};

endmodule
