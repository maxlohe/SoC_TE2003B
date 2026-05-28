module register_file(
    input clk,
    input WE3,
    input [4:0] A1,   
    input [4:0] A2,   
    input [4:0] A3,  
    input [31:0] WD3,
    
    output [31:0] RD1, 
    output [31:0] RD2  
);

    reg [31:0] registers [31:0]; 

    
   //no se puede editar el registro 0
    assign RD1 = (A1 == 5'b0) ? 32'h00000000 : registers[A1];
    assign RD2 = (A2 == 5'b0) ? 32'h00000000 : registers[A2];

   
    always @(posedge clk) begin
        if (WE3) begin
            registers[A3] <= WD3; 
        end
    end

endmodule
