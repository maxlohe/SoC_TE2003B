


module ALU(
    input [31:0] A,     
    input [31:0] B,     
    input [2:0] ALUControl,   
    output reg [31:0] ALUResult,
	 output reg  Zero
);

    always @(*) begin
        case (ALUControl)
            3'b000: ALUResult=A+B;
            3'b001: ALUResult=A-B;
				3'b010: ALUResult=A&B;
				3'b011: ALUResult=A|B;
				3'b101: 	if (A < B) ALUResult=32'b1;
							else ALUResult=32'b0;
							
            default: ALUResult=32'b0;
        endcase
		  
		  if (ALUResult == 32'b0) begin
            Zero = 1'b1;
        end else begin
            Zero = 1'b0;
        end
    end

endmodule