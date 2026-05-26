module control(
    input [5:0] in,        // Opcode (Instruction [31:26])
    input [5:0] func,      // Function code (Instruction [5:0])
    output regdest, alusrc, memtoreg, regwrite, memread, memwrite, branch, aluop1, aluop2,
    
    // NEW CONTROL SIGNALS
    output lwsgt, beqm, swnor, swinc, swv, bclean, balpos
);

    wire rformat, lw, sw, beq;

    // --- EXISTING INSTRUCTION DECODES ---
    assign rformat = ~|in;                                                // Opcode 0
    assign lw      =  in[5] & ~in[4] & ~in[3] & ~in[2] &  in[1] &  in[0]; // Opcode 35
    assign sw      =  in[5] & ~in[4] &  in[3] & ~in[2] &  in[1] &  in[0]; // Opcode 43
    assign beq     = ~in[5] & ~in[4] & ~in[3] &  in[2] & ~in[1] & ~in[0]; // Opcode 4

    // --- NEW I-TYPE & J-TYPE DECODES ---
    assign swinc   =  in[5] & ~in[4] &  in[3] &  in[2] & ~in[1] & ~in[0]; // Opcode 44 (101100)
    assign swv     =  in[5] & ~in[4] & ~in[3] &  in[2] &  in[1] &  in[0]; // Opcode 39 (100111)
    assign bclean  = ~in[5] &  in[4] &  in[3] & ~in[2] & ~in[1] &  in[0]; // Opcode 25 (011001)
    assign balpos  = ~in[5] &  in[4] &  in[3] & ~in[2] &  in[1] &  in[0]; // Opcode 27 (011011)

    // --- NEW R-TYPE DECODES ---
    assign lwsgt   = rformat & ~func[5] &  func[4] & ~func[3] &  func[2] & ~func[1] &  func[0]; // Func 21 (010101)
    assign beqm    = rformat & ~func[5] &  func[4] &  func[3] & ~func[2] & ~func[1] & ~func[0]; // Func 24 (011000)
    assign swnor   = rformat &  func[5] &  func[4] & ~func[3] & ~func[2] & ~func[1] & ~func[0]; // Func 48 (110000)

    // --- MAIN CONTROL SIGNAL ROUTING ---
    assign regdest  = rformat;
    assign alusrc   = lw | sw | swinc | swv; 
    assign memtoreg = lw;
    assign regwrite = (rformat & ~beqm & ~swnor) | lw | balpos;
    assign memread  = lw | lwsgt | beqm;
    assign memwrite = sw | swnor | swinc;
    assign branch   = beq;
    assign aluop1 = rformat & ~lwsgt & ~beqm;
    assign aluop2   = beq;

endmodule
