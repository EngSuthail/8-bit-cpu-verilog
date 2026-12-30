`timescale 1ns/100ps



module control_unit(OPCODE,MUX1SEL, MUX2SEL, ALUOP, WRITEENABLE,BRANCH,JUMP,READ_SIGNAL,WRITE_SIGNAL,WRITE_MUX_SIGNAL);
  input [7:0] OPCODE;
  output reg MUX1SEL, MUX2SEL, WRITEENABLE;
  output reg [2:0] ALUOP;
  output reg BRANCH,JUMP,READ_SIGNAL,WRITE_SIGNAL,WRITE_MUX_SIGNAL;

  always @(*) begin
    #1
    case (OPCODE)
      8'b00000000: begin // Load Immediate
        WRITEENABLE = 1'b1;
        MUX2SEL = 1'b1;
        MUX1SEL = 1'b1;
        ALUOP = 3'b000;
        BRANCH = 1'b0;
        JUMP = 1'b0;

        READ_SIGNAL = 0; // Control signal to Enable reading from memory
        WRITE_SIGNAL = 0; // Write signal is LOW
        WRITE_MUX_SIGNAL = 0; // to Enable writing the data from memory to regfile
      end

      8'b00000001: begin // Load from Register
        WRITEENABLE = 1'b1;
        MUX2SEL = 1'b0;
        MUX1SEL = 1'b1;
        ALUOP = 3'b000;
        BRANCH = 1'b0;
        JUMP = 1'b0;

        READ_SIGNAL = 0; // Control signal to Enable reading from memory
        WRITE_SIGNAL = 0; // Write signal is LOW
        WRITE_MUX_SIGNAL = 0; // to Enable writing the data from memory to regfile
      end

      8'b00000010: begin // ADD (REG1 +REG2)
        WRITEENABLE = 1'b1;
        MUX1SEL = 1'b1;
        MUX2SEL = 1'b0;
        ALUOP = 3'b001;
        BRANCH = 1'b0;
        JUMP = 1'b0;

        READ_SIGNAL = 0; // Control signal to Enable reading from memory
        WRITE_SIGNAL = 0; // Write signal is LOW
        WRITE_MUX_SIGNAL = 0; // to Enable writing the data from memory to regfile
      end

      8'b00000011: begin // SUB (REG1 - REG2 without 2s comp)
        WRITEENABLE = 1'b1;
        MUX1SEL = 1'b0;
        MUX2SEL = 1'b0;
        ALUOP = 3'b001;
        BRANCH = 1'b0;
        JUMP = 1'b0;

        READ_SIGNAL = 0; // Control signal to Enable reading from memory
        WRITE_SIGNAL = 0; // Write signal is LOW
        WRITE_MUX_SIGNAL = 0; // to Enable writing the data from memory to regfile
      end

      8'b00000100: begin // AND
        WRITEENABLE = 1'b1;
        MUX1SEL = 1'b1;
        MUX2SEL = 1'b0;
        ALUOP = 3'b010;
        BRANCH = 1'b0;
        JUMP = 1'b0;

        READ_SIGNAL = 0; // Control signal to Enable reading from memory
        WRITE_SIGNAL = 0; // Write signal is LOW
        WRITE_MUX_SIGNAL = 0; // to Enable writing the data from memory to regfile
      end

      8'b00000101: begin // OR
        WRITEENABLE = 1'b1;
        MUX1SEL = 1'b1;
        MUX2SEL = 1'b0;
        ALUOP = 3'b011;
        BRANCH = 1'b0;
        JUMP = 1'b0;

        READ_SIGNAL = 0; // Control signal to Enable reading from memory
        WRITE_SIGNAL = 0; // Write signal is LOW
        WRITE_MUX_SIGNAL = 0; // to Enable writing the data from memory to regfile
      end

      

      8'b00000110: begin // JUMP
        WRITEENABLE = 1'b0;
        MUX1SEL = 1'bx;
        MUX2SEL = 1'bx;
        ALUOP = 3'bxxx;
        BRANCH = 1'b0;
        JUMP = 1'b1;

        READ_SIGNAL = 0; // Control signal to Enable reading from memory
        WRITE_SIGNAL = 0; // Write signal is LOW
        WRITE_MUX_SIGNAL = 0; // to Enable writing the data from memory to regfile
      end

      8'b00000111: begin // BEQ
        WRITEENABLE = 1'b0;
        MUX1SEL = 1'b0;
        MUX2SEL = 1'b0;
        ALUOP = 3'b001;
        BRANCH = 1'b1;
        JUMP = 1'b0;

        READ_SIGNAL = 0; // Control signal to Enable reading from memory
        WRITE_SIGNAL = 0; // Write signal is LOW
        WRITE_MUX_SIGNAL = 0; // to Enable writing the data from memory to regfile
      end

      8'b00001000: begin //LWD
        WRITEENABLE = 1'b1;
        MUX1SEL = 1'b1;
        MUX2SEL = 1'b0;
        ALUOP = 3'b000;
        BRANCH = 1'b0;
        JUMP = 1'b0;

        READ_SIGNAL = 1; // Control signal to Enable reading from memory
        WRITE_SIGNAL = 0; // Write signal is LOW
        WRITE_MUX_SIGNAL = 1; // to Enable writing the data from memory to regfile
                    
      end

      8'b00001001: begin //LWDI
        WRITEENABLE = 1'b1;
        MUX1SEL = 1'b1;
        MUX2SEL = 1'b1;
        ALUOP = 3'b000;
        BRANCH = 1'b0;
        JUMP = 1'b0;

        READ_SIGNAL = 1; // Control signal to Enable reading from memory
        WRITE_SIGNAL = 0; // Write signal is LOW
        WRITE_MUX_SIGNAL = 1; // to Enable writing the data from memory to regfile
                    
      end

      8'b00001010: begin //SWD
        WRITEENABLE = 1'b0;
        MUX1SEL = 1'b1;
        MUX2SEL = 1'b0;
        ALUOP = 3'b000;
        BRANCH = 1'b0;
        JUMP = 1'b0;

        READ_SIGNAL = 0; // Control signal to Enable reading from memory
        WRITE_SIGNAL = 1; // Write signal is LOW
        WRITE_MUX_SIGNAL = 0; // to Enable writing the data from memory to regfile
                    
      end

      8'b00001011: begin //SWI
        WRITEENABLE = 1'b0;
        MUX1SEL = 1'b1;
        MUX2SEL = 1'b1;
        ALUOP = 3'b000;
        BRANCH = 1'b0;
        JUMP = 1'b0;

        READ_SIGNAL = 0; // Control signal to Enable reading from memory
        WRITE_SIGNAL = 1; // Write signal is LOW
        WRITE_MUX_SIGNAL = 0; // to Enable writing the data from memory to regfile
                    
      end


 

      default: begin
        WRITEENABLE = 1'b0;
        MUX1SEL = 1'bx;
        MUX2SEL = 1'bx;
        ALUOP = 3'bxxx;
        BRANCH = 1'b0;
        JUMP = 1'b0;
        READ_SIGNAL = 0;
        WRITE_SIGNAL = 0;
        WRITE_MUX_SIGNAL = 0;
      end
    endcase
  end
endmodule

module ADDER_BEQ (input [31:0] SHIFT_OUT,input [31:0] PC,output reg[31:0] ADDEROUT);
  always @(*)begin
   #2 ADDEROUT = SHIFT_OUT + PC;
  end
endmodule

module mux32(PCOUT,ADDEROUT, SELECTION, MUX_32_OUT);
  input [31:0] PCOUT,ADDEROUT;
  input SELECTION;
  output [31:0] MUX_32_OUT;

  assign MUX_32_OUT = SELECTION ? ADDEROUT : PCOUT;
endmodule

module AND_GATE(ZERO,BRANCH,AND_OUT);

  input ZERO,BRANCH;
  output reg AND_OUT;
  always @(*)begin
  
    if(ZERO ==1'b1 && BRANCH ==1'b1)begin
      AND_OUT = 1'b1;
    end
    else begin
      AND_OUT = 1'b0;
    end


  end

endmodule

module mux(in0, in1, sel, out);
  input [7:0] in0, in1;
  input sel;
  output [7:0] out;

  assign out = sel ? in1 : in0;
endmodule

module TwosComp(input [7:0] in, output reg [7:0] out);
  always @(*) begin
    #1
    out = ~in + 1;
  end
endmodule

module PcCounter(input CLK, input RESET,input [31:0] MUX4OUT, output reg [31:0] PC,input BUSYWAIT);
  reg [31:0] PCreg;

  always @(posedge CLK) begin

    
  if (RESET == 1'b1) begin
       #1 PC = PCreg;
       //#1 PCreg = 0;
    end else begin
       
       #1 PC = PCreg;
        //#1 PCreg = MUX_32_OUT + 4 ;
    end
  end 
  always @(*) begin

    if(RESET==1'b1)begin
      PCreg = 0;
    end
    else if (BUSYWAIT == 1'b1)begin
      PCreg = PC; // stalled: hold the PC
    end
    else begin
      PCreg = MUX4OUT + 4 ;
    end
    
  end

endmodule



module Shift(
    input [7:0] IMMEDIATE_BEQ,
    output reg [31:0] SHIFT_OUT
    
);
    always @(*) begin
        SHIFT_OUT = {{22{IMMEDIATE_BEQ[7]}}, IMMEDIATE_BEQ, 2'b00}; // sign-extend, then x4
    end
endmodule

module CPU(PC,INSTRUCTION,READ_DATA_MEM,BUSYWAIT,IBUSYWAIT, CLK, RESET,READ_SIGNAL,WRITE_SIGNAL,REGOUT1,ALURESULT);
  input [31:0] INSTRUCTION;
  input CLK, RESET;
  input BUSYWAIT;   // data cache busy
  input IBUSYWAIT;  // instruction cache busy
  input [7:0] READ_DATA_MEM;
  output [31:0] PC;
  output READ_SIGNAL,WRITE_SIGNAL;
  wire [7:0] WRITE_MUX_OUT;
  output wire [7:0] REGOUT1;

  wire [2:0] READREG1, READREG2, WRITEREG;
  wire [7:0] REGOUT2,IMMEDIATE_BEQ;
  wire WRITEENABLE;
  wire [2:0] ALUOP;
  wire [7:0] TWOSOUT;
  wire [7:0] MUX1OUT, MUX2OUT;
  wire MUX1SEL, MUX2SEL;
  wire [7:0] IMMEDIATE;
  output wire [7:0] ALURESULT;
  wire [7:0] OPCODE;
  wire ALUZERO;
  wire BRANCH;
  wire AND_OUT;
  wire [31:0] ADDEROUT,MUX_32_OUT,MUX4INPUT,MUX4OUT;
  wire JUMP;
  wire WRITE_MUX_SIGNAL, READ_CTRL, WRITE_CTRL;

  // Freeze the CPU while either cache is busy. No register write and no new
  // data access may happen while the instruction on the bus is a stale one.
  wire STALL = BUSYWAIT || IBUSYWAIT;
  assign READ_SIGNAL  = READ_CTRL  && !IBUSYWAIT;
  assign WRITE_SIGNAL = WRITE_CTRL && !IBUSYWAIT;

  // Assigning data to relavant unit from the instruction.
  assign OPCODE = INSTRUCTION[31:24];
  assign WRITEREG = INSTRUCTION[23:16];
  assign IMMEDIATE_BEQ = INSTRUCTION[23:16];
  assign READREG1 = INSTRUCTION[15:8];
  assign READREG2 = INSTRUCTION[7:0];
  assign IMMEDIATE = INSTRUCTION[7:0];


  //Instantiating control unit
  control_unit cu(OPCODE, MUX1SEL, MUX2SEL, ALUOP, WRITEENABLE,BRANCH,JUMP,READ_CTRL,WRITE_CTRL,WRITE_MUX_SIGNAL);

  //To check if there is a branch or not
  AND_GATE and1(ALUZERO,BRANCH,AND_OUT);

  //Instantiating register file
  reg_file myreg(WRITE_MUX_OUT, REGOUT1, REGOUT2, WRITEREG, READREG1, READREG2, WRITEENABLE && !STALL, CLK, RESET);


  mux write_mux(ALURESULT,READ_DATA_MEM,WRITE_MUX_SIGNAL,WRITE_MUX_OUT);

  //Twos complement of the regout2
  TwosComp T1(REGOUT2, TWOSOUT);
  
  mux M1(TWOSOUT, REGOUT2, MUX1SEL, MUX1OUT);
  mux M2(MUX1OUT, IMMEDIATE, MUX2SEL, MUX2OUT);

  //Instantiating alu
  alu al1(REGOUT1, MUX2OUT, ALURESULT,ALUZERO, ALUOP);

  //Instantiating pc
  PcCounter PC1(CLK, RESET,MUX4OUT,PC,STALL);
  
  mux32 mux3(PC,ADDEROUT,AND_OUT, MUX_32_OUT);
  mux32 mux4(MUX_32_OUT,ADDEROUT,JUMP, MUX4OUT);

  //Instantiating shifter
  Shift SH(IMMEDIATE_BEQ ,MUX4INPUT);


  ADDER_BEQ adds(MUX4INPUT,PC,ADDEROUT);
endmodule

