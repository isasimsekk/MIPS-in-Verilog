`timescale 1ns / 1ps

module processor_tb;
    processor uut();

    integer i;
    
    // Shadow arrays to track changes
    reg [31:0] prev_reg [0:31];
    reg [7:0]  prev_mem [0:31];

    initial begin
        // Wait 1ns for UUT to load initial memory files, then copy initial state
        #1;
        for (i = 0; i < 32; i = i + 1) begin
            prev_reg[i] = uut.registerfile[i];
            prev_mem[i] = uut.datmem[i];
        end
        
        $display("=======================================================");
        $display("   CONCISE DELTA-PRINT TESTBENCH INITIALIZED");
        $display("=======================================================");
    end

    initial begin
        #38; // Time when signals are stable, right before the clock edge
        
        forever begin
            // Auto-stop condition
            if (uut.instruc === 32'h00000000 || uut.instruc === 32'hxxxxxxxx) begin
                $display("\n[!] End of program reached. Simulation stopping.");
                $finish;
            end

            $display("TIME: %0t ns | PC: %h | Inst: %h", $time, uut.pc, uut.instruc);
            
            // 1. Detect and print changed Registers
            for (i = 0; i < 32; i = i + 1) begin
                if (uut.registerfile[i] !== prev_reg[i]) begin
                    $display("  -> Reg[%0d] updated: %h", i, uut.registerfile[i]);
                    prev_reg[i] = uut.registerfile[i];
                end
            end

            // 2. Detect and print changed Data Memory
            for (i = 0; i < 32; i = i + 1) begin
                if (uut.datmem[i] !== prev_mem[i]) begin
                    $display("  -> Mem[%0d] updated: %h", i, uut.datmem[i]);
                    prev_mem[i] = uut.datmem[i];
                end
            end

            #40; // Proceed to the next period (instruction)
        end
    end

    // Timeout Protection
    initial begin
        #2000; 
        $display("\n[!] WARNING: Maximum simulation time (2000ns) reached.");
        $finish;
    end
endmodule