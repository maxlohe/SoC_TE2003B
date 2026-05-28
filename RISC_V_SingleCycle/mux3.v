

module mux3(
    input [31:0] A,     
    input [31:0] B,     
	 input [31:0] C,
    input [1:0] PCSrc,   
    output reg [31:0] PCnext 
);

    always @(*) begin
        case (PCSrc)
            2'b00: PCnext=A;
            2'b01: PCnext=B;
				2'b10: PCnext=C;
            default: PCnext=32'b0;
        endcase
    end

endmodule