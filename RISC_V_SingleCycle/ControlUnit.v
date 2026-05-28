



module ControlUnit(
	input [6:0] op,
	input Zero,
	
	output reg PCSrc,
	output reg [1:0] ResultSrc,
	output reg MemWrite,
	
	output reg ALUSrc,
	output reg [1:0] ImmSrc,
	output reg RegWrite,
	output reg [1:0] ALUOp
);

reg Branch;
reg Jump;
 always @(*) begin
 
					RegWrite=0;
					ImmSrc=0;
					ALUSrc=0;
					MemWrite=0;
					ResultSrc=0;
					ALUOp=0;
					Branch=0;
					Jump=0;

        case (op)
				//lw
            3: begin
					RegWrite=1;
					ImmSrc=0;
					ALUSrc=1;
					MemWrite=0;
					ResultSrc=1;
					ALUOp=0;
					end
					
				//sw
            35: begin
					RegWrite=0;
					ImmSrc=1;
					ALUSrc=1;
					MemWrite=1;
					ResultSrc=0;
					ALUOp=0;
					end
					
				//R
            51: begin
					RegWrite=1;
					ImmSrc=0;
					ALUSrc=0;
					MemWrite=0;
					ResultSrc=0;
					ALUOp=2;
					end
				//beq
            99: begin
					RegWrite=0;
					ImmSrc=2;
					ALUSrc=0;
					MemWrite=0;
					ResultSrc=0;
					ALUOp=1;
					Branch=1;
					end
				//i
            19: begin
					RegWrite=1;
					ImmSrc=0;
					ALUSrc=1;
					MemWrite=0;
					ResultSrc=0;
					ALUOp=2;
					end
				//i
            111: begin
					RegWrite=1;
					ImmSrc=3;
					ALUSrc=0;
					MemWrite=0;
					ResultSrc=2;
					ALUOp=0;
					Jump=1;
					end
				
				
        endcase
		  PCSrc=Jump|(Branch&Zero);
		  
    end

endmodule