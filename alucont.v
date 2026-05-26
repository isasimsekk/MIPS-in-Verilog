module alucont(aluop1, aluop0, f5, f4, f3, f2, f1, f0, gout);
    
    input aluop1, aluop0, f5, f4, f3, f2, f1, f0;
    output reg [2:0] gout;

    always @(*)    begin
        if(~(aluop1|aluop0)) gout = 3'b010; // lw/sw -> ADD
        if(aluop0)           gout = 3'b110; // beq -> SUB
        
        if(aluop1) // R-type
        begin
            // Original logic, but safe-guarded against f4=1 to prevent clashing with swnor
            if (~f4 & ~(f3|f2|f1|f0)) gout = 3'b010; // function code=xx0000, ALU control=010 (add)
            if (f1 & f3)              gout = 3'b111; // function code=xx1x1x, ALU control=111 (slt)
            if (f1 & ~f3)             gout = 3'b110; // function code=xx0x10, ALU control=110 (sub)
            if (f2 & f0)              gout = 3'b001; // function code=xxx1x1, ALU control=001 (or)
            if (f2 & ~f0)             gout = 3'b000; // function code=xxx1x0, ALU control=000 (and)
            
            // --- NEW INSTRUCTION ---
            // swnor function code is 48 (110000). f4 is 1, and f3-f0 are 0.
            if (f4 & ~(f3|f2|f1|f0))  gout = 3'b100; // function code=xx10000, ALU control=100 (nor)
        end
    end
endmodule
