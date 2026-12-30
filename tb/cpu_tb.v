// Runs a program and prints the registers and the CPU's view of data memory.
//   vvp build/cpu_tb.vvp +prog=programs/lab6_demo.mem +cycles=2000 [+wave]
`timescale 1ns/100ps
module cpu_tb;
    reg CLK, RESET;
    reg [8*200:1] prog;
    integer cycles, i;
    reg [36:0] line;

    cpu_system dut(CLK, RESET);
    always #4 CLK = ~CLK;

    // A byte as the CPU sees it: from the cache if present, else from memory
    function [7:0] peek(input [7:0] a);
        begin
            line = dut.dcache1.cache_block[a[4:2]];
            if (line[36] && line[34:32] == a[7:5])
                case (a[1:0])
                    2'b00: peek = line[31:24];
                    2'b01: peek = line[23:16];
                    2'b10: peek = line[15:8];
                    2'b11: peek = line[7:0];
                endcase
            else peek = dut.dmem.memory_array[a];
        end
    endfunction

    initial begin
        if (!$value$plusargs("prog=%s", prog)) prog = "programs/lab6_demo.mem";
        if (!$value$plusargs("cycles=%d", cycles)) cycles = 2000;
        if ($test$plusargs("wave")) begin
            $dumpfile("build/cpu_tb.vcd");
            $dumpvars(0, cpu_tb);
        end
        #0.1;
        for (i = 0; i < 1024; i = i + 1) dut.imem.instr_mem[i] = 0; // unused = loadi r0 0
        $readmemb(prog, dut.imem.instr_mem);
        CLK = 0; RESET = 1;
        #14 RESET = 0;
        repeat (cycles) @(posedge CLK);
        #2;
        $write("REGS");
        for (i = 0; i < 8; i = i + 1) $write(" %0d", dut.mycpu.myreg.Reg[i]);
        $write("\nMEM");
        for (i = 0; i < 256; i = i + 1) $write(" %0d", peek(i[7:0]));
        $write("\nPC %0d\n", dut.PC);
        $finish;
    end
endmodule
