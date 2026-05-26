`timescale 1ns / 1ps
module processor;
reg [31:0] pc; //32-bit program counter
reg clk; //clock
reg [7:0] datmem[0:31],mem[0:31]; //32-size data and instruction memory (8 bit(1 byte) for each location)

wire [31:0] 
dataa,	//Read data 1 output of Register File
datab,	//Read data 2 output of Register File
out2,	//Output of mux with ALUSrc control-mult2
out3,	//Output of mux with MemToReg control-mult3
out4,	//Output of mux with (Branch&ALUZero) control-mult4
sum,	//ALU result
extad,	//Output of sign-extend unit
adder1out,	//Output of adder which adds PC and 4-add1
adder2out,	//Output of adder which adds PC+4 and 2 shifted sign-extend result-add2
sextad;	//Output of shift left 2 unit

wire [5:0] inst31_26;	//31-26 bits of instruction
wire [4:0] 
inst25_21,	//25-21 bits of instruction
inst20_16,	//20-16 bits of instruction
inst15_11,	//15-11 bits of instruction
out1;		//Write data input of Register File

wire [15:0] inst15_0;	//15-0 bits of instruction
wire [31:0] instruc,	//current instruction
dpack;	//Read data output of memory (data read from memory)
wire [2:0] gout;	//Output of ALU control unit
wire zout, pcsrc;

//Control signals
wire regdest,alusrc,memtoreg,regwrite,memread,memwrite,branch,aluop1,aluop0;

//32-size register file
reg [31:0] registerfile[0:31];
integer i;


// =========================================================
// 1. NEW DATAPATH WIRES & REGISTERS
// =========================================================
wire lwsgt, beqm, swnor, swinc, swv, bclean, balpos;

// Status Register Flags
wire alu_z, alu_n, alu_v;
reg status_Z, status_N, status_V;

// Datapath modification wires
wire [31:0] data_out3;         // 3rd Read Port ($rd)
wire [31:0] shamt_extended;    // 5-bit sign extended
wire [31:0] alu_b_input;       // Input to Main ALU
wire [31:0] alu2_out;          // ALU-2 Output
wire alu2_z, alu2_n, alu2_v;   // ALU-2 Flags

// Memory overrides
wire [31:0] rt_plus_1, swinc_mux_out, final_mem_write_data;
wire [31:0] final_mem_address;
wire final_mem_write_en;

// PC overrides
wire bclean_cond, balpos_cond, jump_cond, beqm_cond;
wire [31:0] jump_address, out5, next_pc;

// Write Back overrides
wire [4:0]  final_write_reg;
wire [31:0] final_write_data, lwsgt_write_data;

// =========================================================
// 2. STATUS REGISTER UPDATE
// =========================================================
always @(posedge clk) begin
    status_Z <= alu_z;
    status_N <= alu_n;
    status_V <= alu_v;
end


// =========================================================
// 3. MEMORY LOGIC (UPDATED FOR swinc, swnor, swv)
// =========================================================
// swv Address Bypass & Conditional Write
assign final_mem_address = swv ? dataa : sum; 
assign final_mem_write_en = memwrite | (swv & status_V);

// swinc & swnor Data Bypass
assign rt_plus_1 = datab + 32'd1;
assign swinc_mux_out = swinc ? rt_plus_1 : datab;
assign final_mem_write_data = swnor ? data_out3 : swinc_mux_out;

always @(posedge clk) begin
    //write data to memory using NEW bypasses
    if (final_mem_write_en) begin 
        datmem[final_mem_address[4:0]+3] = final_mem_write_data[7:0];
        datmem[final_mem_address[4:0]+2] = final_mem_write_data[15:8];
        datmem[final_mem_address[4:0]+1] = final_mem_write_data[23:16];
        datmem[final_mem_address[4:0]]   = final_mem_write_data[31:24];
    end
end

//instruction memory
assign instruc={mem[pc[4:0]],mem[pc[4:0]+1],mem[pc[4:0]+2],mem[pc[4:0]+3]};
assign inst31_26=instruc[31:26];
assign inst25_21=instruc[25:21];
assign inst20_16=instruc[20:16];
assign inst15_11=instruc[15:11];
assign inst15_0=instruc[15:0];

//read data from memory (Using NEW bypass address)
assign dpack={datmem[final_mem_address[4:0]],datmem[final_mem_address[4:0]+1],datmem[final_mem_address[4:0]+2],datmem[final_mem_address[4:0]+3]};


// =========================================================
// 4. REGISTER FILE LOGIC (UPDATED FOR data_out3, balpos, lwsgt)
// =========================================================
assign dataa=registerfile[inst25_21];//Read register 1
assign datab=registerfile[inst20_16];//Read register 2
assign data_out3=registerfile[inst15_11]; // NEW: Read register 3 ($rd)

// Link Logic (balpos)
assign final_write_reg = balpos ? 5'b11111 : out1;   // Force Reg 31 if balpos
assign final_write_data = balpos ? adder1out : out3; // Force PC+4 if balpos

// lwsgt Write Back Logic (Zero-extended N flag from ALU-2)
assign lwsgt_write_data = lwsgt ? {31'b0, alu2_n} : final_write_data;

// --- NEW WIRE: Only allow the write if it's a standard regwrite OR a successful balpos branch ---
wire regwrite_final = regwrite | balpos_cond;

always @(posedge clk) begin
    if (regwrite_final) begin 
        registerfile[final_write_reg] <= lwsgt_write_data;
    end
end


// =========================================================
// 5. DATAPATH MULTIPLEXERS & LOGIC
// =========================================================
mult2_to_1_5  mult1(out1, instruc[20:16],instruc[15:11],regdest);
mult2_to_1_32 mult2(out2, datab,extad,alusrc);
mult2_to_1_32 mult3(out3, sum,dpack,memtoreg);
mult2_to_1_32 mult4(out4, adder1out,adder2out,pcsrc);

// NEW ALUSrc Override (Chained after mult2 for lwsgt/beqm shamt)
assign shamt_extended = { {27{instruc[10]}}, instruc[10:6] }; // Inline sign-extend 5-bit
assign alu_b_input = (lwsgt | beqm) ? shamt_extended : out2;


// =========================================================
// 6. PC AND BRANCHING LOGIC (UPDATED FOR JUMPS AND BEQM)
// =========================================================
assign pcsrc=branch && alu_z; // Changed to use new alu_z flag

// J-Type Jump Address Calculation
assign jump_address = {adder1out[31:28], instruc[25:0], 2'b00};

// bclean & balpos Conditions
assign bclean_cond = bclean & ~status_Z & ~status_N & ~status_V;
assign balpos_cond = balpos & ~status_Z & ~status_N;
assign jump_cond = bclean_cond | balpos_cond;

assign out5 = jump_cond ? jump_address : out4; // Jump MUX

// beqm Condition (Check ALU-2 Zero flag)
assign beqm_cond = beqm & alu2_z;
assign next_pc = beqm_cond ? data_out3 : out5; // beqm MUX

// Load PC
always @(negedge clk) begin
    pc = next_pc;
end


// =========================================================
// 7. ALU, ADDERS, AND CONTROL INSTANTIATIONS
// =========================================================
// Main ALU (Added N and V flags)
alu32 alu1(sum, dataa, alu_b_input, alu_z, alu_n, alu_v, gout);

// NEW ALU-2 (Hardcoded to Subtract: 3'b110)
alu32 alu2(alu2_out, dpack, datab, alu2_z, alu2_n, alu2_v, 3'b110);

adder add1(pc,32'h4,adder1out);
adder add2(adder1out,sextad,adder2out);

// Updated Control Unit
control cont(instruc[31:26], instruc[5:0], regdest, alusrc, memtoreg, regwrite, memread, memwrite, branch, aluop1, aluop0,
             lwsgt, beqm, swnor, swinc, swv, bclean, balpos);

// Updated ALU Control Unit
alucont acont(aluop1, aluop0, instruc[5], instruc[4], instruc[3], instruc[2], instruc[1], instruc[0], gout);

signext sext(instruc[15:0],extad);
shift shift2(sextad,extad);


// =========================================================
// 8. INITIALIZATION & MONITORING
// =========================================================
initial begin
    $readmemh("initDM.dat",datmem); 
    $readmemh("initIM.dat",mem);
    $readmemh("initReg.dat",registerfile);

	for(i=0; i<31; i=i+1)
	$display("Instruction Memory[%0d]= %h  Data Memory[%0d]= %h   Register[%0d]= %h",
	i,mem[i], i,datmem[i], i,registerfile[i]);
end

initial begin
    pc=0;
    #400 $stop;
end
	
initial begin
    clk=1;
    forever #20  clk=~clk;
end


endmodule
