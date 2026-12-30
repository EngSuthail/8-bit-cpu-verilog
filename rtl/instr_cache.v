`timescale 1ns/100ps

module instr_cache (
    clock,
    reset,
    address,
    read_instr,
    busywait,
    mem_busywait,
    mem_readdata,
    mem_address,
    mem_read
    );

    input           clock;
    input           reset;
    input[9:0]      address;
    output reg [31:0]read_instr;
    output          busywait;
    input           mem_busywait;
    input[127:0]     mem_readdata;
    output reg[5:0] mem_address;
    output reg      mem_read;

    /*
    Combinational part for indexing, tag comparison for hit deciding, etc.
    */

    //Declaring reg for instruction cache
    reg[131:0] instr_cache_block[7:0];
    reg hit;

    // decode values of index, tag, and offset from incoming address
    wire[2:0] index, tag;
    wire[1:0] offset;
    assign {tag,index,offset} = address[9:2];

    // -----------------------------------------------------------------
    // Stall the CPU until the current access hits
    assign busywait = !hit;

    // ----------------------------------------------------
    reg[131:0] instr_cache_block_data;
    reg[31:0] data_out;

    // Select the correct block using the index
    always@(*)
    begin
    case(index)
            3'b000:  instr_cache_block_data =  instr_cache_block[0];
            3'b001:  instr_cache_block_data =  instr_cache_block[1];
            3'b010:  instr_cache_block_data =  instr_cache_block[2]; 
            3'b011:  instr_cache_block_data =  instr_cache_block[3]; 
            3'b100:  instr_cache_block_data =  instr_cache_block[4];
            3'b101:  instr_cache_block_data =  instr_cache_block[5];
            3'b110:  instr_cache_block_data =  instr_cache_block[6]; 
            3'b111:  instr_cache_block_data =  instr_cache_block[7];  
    endcase
    end

    // Extract the stored data, valid_bit and cache_tag.
    // has a delay of #1
    wire[2:0] instr_cache_tag;
    wire[127:0] instr_block_data;
    wire cache_valid;

    assign {cache_valid,instr_cache_tag,instr_block_data} = instr_cache_block_data;

    // ----------------------------------------------------------------------
    // Instantiate the comparator
    // HIGH if tag_cache is equal to tag in address
    wire cmpr_result;
    comparator comparator1(instr_cache_tag,tag,cmpr_result);

    always@(*)
    // Select the correct word using the offset
    begin
    #1
    case(offset)
            2'b11:  data_out = instr_block_data[31:0];
            2'b10:  data_out = instr_block_data[63:32];
            2'b01:  data_out = instr_block_data[95:64]; 
            2'b00:  data_out = instr_block_data[127:96]; 
    endcase
    end

    // Detect hit or miss
    always@(*)
    begin
        #0.9 hit = cmpr_result && cache_valid;
    end
    

    // ---------------------------------------------------------------------

    //Read the cache asynchronously
    // Data word selection has a latency of #1 but this overlaps with the tag comparison
    always @(*)
    if(hit)
    begin
        #1 read_instr = data_out;
    end

    integer i;

    //Reset memory
    always @(posedge reset)
    begin
        if (reset)
        begin
            for (i=0;i<8; i=i+1)
                instr_cache_block[i] = 0;
            read_instr = 0;            
        end
    end

    

    /* Cache Controller FSM Start */

    parameter IDLE = 1'b0, MEM_READ = 1'b1;
    reg state, next_state;

    // combinational next state logic
    always @(*)
    begin
        case (state)
            IDLE:
                if (!hit)  
                    next_state = MEM_READ;
                else
                    next_state = IDLE;
            
            MEM_READ:
                if (!mem_busywait)
                    next_state = IDLE;
                else    
                    next_state = MEM_READ;            
        endcase
    end

    // combinational output logic
    always @(*)
    begin
        case(state)
            IDLE:
            begin
                mem_read = 0;
                mem_address = 6'dx;
            end
         
            MEM_READ: 
            begin
                mem_read = 1;
                mem_address = {tag, index};
                #1 //delay to write data loaded from memory to cache
                if(!mem_busywait) begin
                  instr_cache_block[index][127:0] = {mem_readdata[31:0],mem_readdata[63:32],mem_readdata[95:64],mem_readdata[127:96]};
                  instr_cache_block[index][131:128] = {1'b1,tag}; 
                end
            end
        endcase
    end

    // sequential logic for state transitioning 
    always @(posedge clock, reset)
    begin
        if(reset)
            state = IDLE;
        else
            state = next_state;
    end
    /* Cache Controller FSM End */

endmodule
