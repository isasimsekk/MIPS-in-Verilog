module signext5(in1, out1);
    input [4:0] in1;         // 5-bit input (shamt)
    output [31:0] out1;      // 32-bit output

    // Duplicate the 4th bit (the sign bit of the 5-bit input) 27 times
    assign out1 = {{ 27 {in1[4]}}, in1};
endmodule