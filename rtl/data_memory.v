// 256-byte data memory with 4-byte (32-bit) blocks, used behind the data cache.
// Written to replace the missing Lab 6 Part 2 memory module, following the lab
// sheet: 6-bit block address, 5 cycles (#40) per byte, so 20 cycles per block.
`timescale 1ns/100ps
module data_memory(clock, reset, read, write, address, writedata, readdata, busywait);
    input             clock, reset, read, write;
    input      [5:0]  address;
    input      [31:0] writedata;
    output reg [31:0] readdata;
    output reg        busywait;

    reg [7:0] memory_array [255:0];
    reg readaccess, writeaccess;
    integer i;

    // Detect an incoming access
    always @(read, write) begin
        busywait    = (read || write);
        readaccess  = (read && !write);
        writeaccess = (!read && write);
    end

    always @(posedge clock) begin
        if (readaccess) begin
            #40 readdata[7:0]   = memory_array[{address, 2'b00}];
            #40 readdata[15:8]  = memory_array[{address, 2'b01}];
            #40 readdata[23:16] = memory_array[{address, 2'b10}];
            #40 readdata[31:24] = memory_array[{address, 2'b11}];
            busywait   = 0;
            readaccess = 0;
        end
        if (writeaccess) begin
            #40 memory_array[{address, 2'b00}] = writedata[7:0];
            #40 memory_array[{address, 2'b01}] = writedata[15:8];
            #40 memory_array[{address, 2'b10}] = writedata[23:16];
            #40 memory_array[{address, 2'b11}] = writedata[31:24];
            busywait    = 0;
            writeaccess = 0;
        end
    end

    always @(posedge reset) begin
        for (i = 0; i < 256; i = i + 1) memory_array[i] = 0;
        busywait = 0; readaccess = 0; writeaccess = 0;
    end
endmodule
