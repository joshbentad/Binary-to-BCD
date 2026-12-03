`timescale 1ns / 1ps

module sim_bin2bcd;
    reg  [7:0] bin;
    wire [11:0] bcd;

    bin2bcd uut (
        .bin(bin),
        .bcd(bcd)
    );

    initial begin
        bin = 8'd0;   #10; // Expected output: 000 0000 0000
        bin = 8'd9;   #10; // Expected output: 000 0000 1001
        bin = 8'd45;  #10; // Expected output: 000 0100 0101 (4, 5)
        bin = 8'd255; #10; // Expected output: 010 0101 0101 (2, 5, 5)
        $finish;
    end
endmodule