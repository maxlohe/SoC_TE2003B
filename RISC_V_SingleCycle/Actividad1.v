module Actividad1(
    input clk,
    input reset,
	 //Simular el procesador completo con el testbench top_tb.v.
	// Observa señales clave: PC, instruction, ALUResult, RegWrite, MemRead, MemWrite, Branch, etc.
    output [31:0] PCcurrent, 
	 output [31:0] instructioncurrent, 
    output [31:0] ALUcurrent,
	 output RegWritecurrent,
	 //output MemReadcurrent,
	 output MemWritecurrent
	 //output Branchcurrent
);


    wire [31:0] PCNext;
    wire [31:0] PC_wire;
    wire [31:0] PCPlus4;
    wire [31:0] PCTarget;
    wire [31:0] Instr;
    wire [31:0] ImmExt;
    wire [31:0] RD1;
    wire [31:0] RD2;
    wire [31:0] Result;
    wire [31:0] SrcB;
    wire [31:0] ALUResult;
    wire Zero;
    wire [31:0] ReadData;
    
    // salidas de control unit
    wire PCSrc;
    wire [1:0] ResultSrc;
    wire MemWrite;
    wire [2:0] ALUControl;
    wire ALUSrc;
    wire [1:0] ImmSrc;
    wire RegWrite;
    wire [1:0] ALUOp;

    //monitoreo
    assign PCcurrent=PC_wire;
	 assign instructioncurrent=Instr;
    assign ALUcurrent=ALUResult;
	 assign RegWritecurrent=RegWrite;
	// assign MemReadcurrent=MemRead;
	 assign MemWritecurrent=MemWrite;
	// assign Branchcurrent=Branch;

    
 
	 PC my_PC (
    .clk(clk),
    .reset(reset),     
    .PCNext(PCNext),    
    .PC(PC_wire)      
);
    
    instruction_memory my_instruction_memory (
        .clk(clk),
        .A(PC_wire),
        .RD(Instr)
    );

    
    ControlUnit my_ControlUnit (
        .op(Instr[6:0]),
        .Zero(Zero),
        .PCSrc(PCSrc),
        .ResultSrc(ResultSrc),
        .MemWrite(MemWrite),
        .ALUSrc(ALUSrc),
        .ImmSrc(ImmSrc),
        .RegWrite(RegWrite),
        .ALUOp(ALUOp)
    );

    
    ALUDecoder my_ALUDecoder (
        .ALUOp(ALUOp),
        .op(Instr[5]),        
        .funct3(Instr[14:12]),
        .funct7(Instr[30]),    
        .ALUControl(ALUControl)
    );

    
register_file my_register_file (
        .clk(clk),
        .WE3(RegWrite),
        .A1(Instr[19:15]),  // Conexión directa de 5 bits
        .A2(Instr[24:20]),  // Conexión directa de 5 bits
        .A3(Instr[11:7]),   // Conexión directa de 5 bits
        .WD3(Result),
        .RD1(RD1),
        .RD2(RD2)
    );

    
    Extend my_Extend (
        .instr(Instr[31:7]),
        .ImmSrc(ImmSrc),
        .ImmExt(ImmExt)
    );

    
    mux2 my_mux_srcb (
        .A(RD2),
        .B(ImmExt),
        .PCSrc(ALUSrc), 
        .PCnext(SrcB)   
    );

    
    ALU my_ALU (
        .A(RD1),   
        .B(SrcB),
        .ALUControl(ALUControl),
        .ALUResult(ALUResult),
        .Zero(Zero)
    );


    data_memory my_data_memory (
        .clk(clk),
        .WE(MemWrite),
        .A(ALUResult),
        .WD(RD2),
        .RD(ReadData)
    );


    mux3 my_mux_result (
        .A(ALUResult),
        .B(ReadData),
        .C(PCPlus4),
        .PCSrc(ResultSrc), 
        .PCnext(Result)    
    );

    
    adder my_adder_pc4 (
        .A(PC_wire),
        .B(32'd4),
        .Result(PCPlus4)
    );

    
    adder my_adder_pctarget (
        .A(PC_wire),
        .B(ImmExt),
        .Result(PCTarget)
    );

    
    mux2 my_mux_pcnext (
        .A(PCPlus4),
        .B(PCTarget),
        .PCSrc(PCSrc),
        .PCnext(PCNext)
    );

endmodule