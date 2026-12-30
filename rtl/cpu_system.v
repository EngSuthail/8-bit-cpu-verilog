// Top level: CPU + instruction cache/memory + data cache/memory
`timescale 1ns/100ps
module cpu_system(input CLK, input RESET);
    wire [31:0]  PC, INSTRUCTION;
    wire         READ, WRITE, DBUSY, IBUSY;
    wire [7:0]   ADDRESS, WRITEDATA, READDATA;

    wire         MEM_READ, MEM_WRITE, MEM_BUSY;
    wire [5:0]   MEM_ADDRESS;
    wire [31:0]  MEM_READDATA, MEM_WRITEDATA;

    wire         IMEM_READ, IMEM_BUSY;
    wire [5:0]   IMEM_ADDRESS;
    wire [127:0] IMEM_READDATA;

    CPU mycpu(PC, INSTRUCTION, READDATA, DBUSY, IBUSY, CLK, RESET,
              READ, WRITE, WRITEDATA, ADDRESS);

    instr_cache icache(CLK, RESET, PC[9:0], INSTRUCTION, IBUSY,
                       IMEM_BUSY, IMEM_READDATA, IMEM_ADDRESS, IMEM_READ);
    instr_mem   imem(CLK, RESET, IMEM_READ, IMEM_ADDRESS, IMEM_READDATA, IMEM_BUSY);

    dcache      dcache1(CLK, RESET, READ, WRITE, ADDRESS, WRITEDATA, READDATA, DBUSY,
                        MEM_BUSY, MEM_READDATA, MEM_WRITEDATA, MEM_ADDRESS, MEM_READ, MEM_WRITE);
    data_memory dmem(CLK, RESET, MEM_READ, MEM_WRITE, MEM_ADDRESS,
                     MEM_WRITEDATA, MEM_READDATA, MEM_BUSY);
endmodule
