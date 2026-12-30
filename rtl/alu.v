`timescale 1ns/100ps
module alu(DATA1, DATA2, RESULT, ZERO,SELECT);
input [7:0] DATA2;
input [7:0] DATA1;
input [2:0] SELECT;
output [7:0] RESULT;
output ZERO;
wire [7:0] FOUT,ADDOUT,ANDOUT,OROUT;

FORWARD F1(DATA1,DATA2,FOUT);
ADD ADD1(DATA1,DATA2,ADDOUT);
AND A1(DATA1,DATA2,ANDOUT);
OR O1(DATA1,DATA2,OROUT);
MUX M1(FOUT,ADDOUT,ANDOUT,OROUT,SELECT,RESULT,ZERO);



endmodule


module AND(DATA1,DATA2,ANDOUT);
input [7:0] DATA1;
input [7:0] DATA2;
output [7:0] ANDOUT;

assign #1 ANDOUT = DATA1 & DATA2;
endmodule

module OR(DATA1,DATA2,OROUT);
input [7:0] DATA1;
input [7:0] DATA2;
output [7:0] OROUT;

assign #1 OROUT = DATA1 | DATA2;
endmodule

module FORWARD(DATA1,DATA2,FOUT);
input [7:0] DATA1;
input [7:0] DATA2;
output [7:0] FOUT;

assign #1 FOUT = DATA2;
endmodule

module ADD(DATA1,DATA2,ADDOUT);
input [7:0] DATA1;
input [7:0] DATA2;
output [7:0] ADDOUT;

assign #2 ADDOUT = DATA1+DATA2;

endmodule




module MUX(IN0,IN1,IN2,IN3,SEL,RESULT,ZERO);
input [7:0] IN0,IN1,IN2,IN3;
input [2:0] SEL;
output reg [7:0] RESULT;
output reg ZERO;

always @(*) begin
  if(SEL == 3'b000)begin
    RESULT = IN0;
    ZERO = 1'b0;
  end
  else if (SEL == 3'b001)begin
      RESULT = IN1;
      if(RESULT==8'b00000000) begin //CHECK
        ZERO = 1'b1;
      end 
      else begin 
        ZERO = 1'b0;
      end
  
  end
  else if (SEL == 3'b010)begin
      RESULT = IN2;
      ZERO = 1'b0;
  end
  else if (SEL == 3'b011)begin
      RESULT = IN3;
      ZERO = 1'b0;
  end
  else begin
      RESULT = 8'bxxxxxxxx;
      ZERO = 1'b0;
  end

end
endmodule
