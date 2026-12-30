`timescale 1ns/100ps
module reg_file(IN,OUT1,OUT2,INADDRESS,OUT1ADDRESS,OUT2ADDRESS, WRITE, CLK, RESET);

    input [2:0] OUT1ADDRESS,OUT2ADDRESS,INADDRESS;
    input [7:0] IN;
    output reg [7:0] OUT1,OUT2;
    input CLK,RESET,WRITE;

    reg [7:0] Reg[7:0];


  always @(*) begin
        #2
         OUT1 <= Reg[OUT1ADDRESS];
         OUT2 <= Reg[OUT2ADDRESS];
    end


always @(posedge CLK) begin
    if (RESET) begin
     #1
        Reg[0] = 8'b00000000;
        Reg[1] = 8'b00000000;
        Reg[2] = 8'b00000000;
        Reg[3] = 8'b00000000;
        Reg[4] = 8'b00000000;
        Reg[5] = 8'b00000000;
        Reg[6] <= 8'b00000000;
        Reg[7] <= 8'b00000000;
    end 
    else if (WRITE) begin
        #1 Reg[INADDRESS] <= IN;
    end
end

endmodule
