`timescale 1ns / 1ps
module Actividad1_tb;

    reg clk;
    reg reset;
    
    wire [31:0] PCcurrent;
    wire [31:0] instructioncurrent;
    wire [31:0] ALUcurrent;
    wire RegWritecurrent;
    wire MemWritecurrent;

    Actividad1 uut (
        .clk(clk),
        .reset(reset),
        .PCcurrent(PCcurrent),
        .instructioncurrent(instructioncurrent),
        .ALUcurrent(ALUcurrent),
        .RegWritecurrent(RegWritecurrent),
        .MemWritecurrent(MemWritecurrent)
    );

   
    always begin
        #5 clk = ~clk;
    end

    
    initial begin
        clk = 0;
        reset = 1;    
        #15;          
        reset = 0;    
        
        
        $display("Tiempo\t PC\t\t Instruccion\t ALUResult\t RegWrite\t MemWrite");
        
        
        #200;
        
        $finish;
    end

    
    always @(negedge clk) begin
        if (!reset) begin 
            $display("%0dns\t 0x%h\t 0x%h\t 0x%h\t %b\t\t %b", 
                     $time, PCcurrent, instructioncurrent, ALUcurrent, RegWritecurrent, MemWritecurrent);
        end
    end

endmodule