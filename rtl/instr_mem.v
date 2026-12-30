// Instruction memory module supplied with CO224 Lab 6 (Part 3)
// Change: the program is now loaded by the testbench instead of a fixed file name
`timescale 1ns/100ps
module instr_mem(
    clock,
    reset,
    read,
    address,
    read_instr,
    busywait
);
input           clock;
input           reset;
input           read;
input[5:0]      address;
output reg [127:0]read_instr;
output reg      busywait;

//Declare intrucstion memory array 1024x8-bits 
reg [7:0] instr_mem[1023:0];

initial
begin
    busywait = 0;
	readaccess = 0;
end

//Detecting an incoming memory access
reg readaccess;
always @(read)
begin
	busywait = (read)? 1 : 0;
    readaccess = (read)? 1: 0;
end

//Reading & writing
always @(posedge clock)
begin
    if(readaccess)
    begin
        read_instr[7:0]     = #40 instr_mem[{address,4'b0000}];
        read_instr[15:8]    = #40 instr_mem[{address,4'b0001}];
		read_instr[23:16]   = #40 instr_mem[{address,4'b0010}];
		read_instr[31:24]   = #40 instr_mem[{address,4'b0011}];
		read_instr[39:32]   = #40 instr_mem[{address,4'b0100}];
		read_instr[47:40]   = #40 instr_mem[{address,4'b0101}];
		read_instr[55:48]   = #40 instr_mem[{address,4'b0110}];
		read_instr[63:56]   = #40 instr_mem[{address,4'b0111}];
		read_instr[71:64]   = #40 instr_mem[{address,4'b1000}];
		read_instr[79:72]   = #40 instr_mem[{address,4'b1001}];
		read_instr[87:80]   = #40 instr_mem[{address,4'b1010}];
		read_instr[95:88]   = #40 instr_mem[{address,4'b1011}];
		read_instr[103:96]  = #40 instr_mem[{address,4'b1100}];
		read_instr[111:104] = #40 instr_mem[{address,4'b1101}];
		read_instr[119:112] = #40 instr_mem[{address,4'b1110}];
		read_instr[127:120] = #40 instr_mem[{address,4'b1111}];
        busywait = 0;
		readaccess = 0;
    end
end
endmodule
