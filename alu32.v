module alu32(sum, a, b, zout, nout, vout, gin); 
    
    output reg [31:0] sum;
    input [31:0] a, b;
    input [2:0] gin;
    
    // NEW STATUS FLAGS
    output reg zout, nout, vout; 
    
    reg [31:0] less;

    always @(*) // Using (*) triggers the block anytime any input changes
    begin
        // --- 1. THE MATH OPERATIONS ---
        case(gin)
            3'b010: sum = a + b;            // ADD
            3'b110: sum = a + 1 + (~b);     // SUB
            3'b111: begin                   // SLT
                        less = a + 1 + (~b);
                        if (less[31]) sum = 32'b1;    
                        else sum = 32'b0;
                    end
            3'b000: sum = a & b;            // AND
            3'b001: sum = a | b;            // OR
            
            // --- NEW INSTRUCTION ---
            3'b100: sum = ~(a | b);         // NOR (Used by swnor)
            
            default: sum = 32'bx;    
        endcase

        // --- 2. CALCULATE THE Z FLAG (Zero) ---
        zout = ~(|sum);

        // --- 3. CALCULATE THE N FLAG (Negative) ---
        // A number is negative if its most significant bit (bit 31) is 1.
        nout = sum[31];

        // --- 4. CALCULATE THE V FLAG (Overflow) ---
        // Overflow happens if adding two positives makes a negative, 
        // or adding two negatives makes a positive.
        if (gin == 3'b010) // If ADDING
            vout = (~a[31] & ~b[31] & sum[31]) | (a[31] & b[31] & ~sum[31]);
            
        else if (gin == 3'b110 || gin == 3'b111) // If SUBTRACTING
            vout = (~a[31] & b[31] & sum[31]) | (a[31] & ~b[31] & ~sum[31]);
            
        else // Logical operations (AND, OR, NOR) do not cause overflow
            vout = 1'b0; 
    end
endmodule
