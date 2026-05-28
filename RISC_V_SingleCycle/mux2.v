
module mux2(
    input [31:0] A,     
    input [31:0] B,     
    input PCSrc,   
    output reg [31:0] PCnext 
);

    always @(*) begin
        case (PCSrc)
            1'b0: PCnext=A;
            1'b1: PCnext=B;
            default: PCnext=32'b0;
        endcase
    end

endmodule