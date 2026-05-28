




module data_memory( //?
	input clk,
	input WE,
	input [31:0] A,
	input [31:0] WD,
	
	output reg [31:0] RD
);

	reg [31:0] data_mem [31:0]; //0:10_000
	
	
	always @(posedge clk)
		begin
			if (WE) data_mem[A]<= WD;
			else 	RD <= data_mem[A[31:2]];
		end

endmodule