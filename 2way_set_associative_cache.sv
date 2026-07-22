// ABDUL RAFAY
// PSEB USTP INSPIRE SESSION
// SIR SYED UNIVERSITY OF ENGINEERING & TECHNOLOGY
// WEEK # 03 (RTL)
// 2-WAY SET-ASSOCIATIVE CACHE
module cache_2way (
    input  logic        clk,
    input  logic        reset,
    input  logic [15:0] addr,           
    input  logic [31:0] data_in,        
    input  logic        read_en,
    input  logic        write_en,
    input  logic        write_through,  
    input  logic        write_allocate, 
    output logic [31:0] data_out,
    output logic        hit,
    output logic        miss,
    output logic        mem_write_req,
    output logic [31:0] mem_write_data,
    output logic [15:0] mem_write_addr
);
    logic [9:0] tag;
    logic [3:0] index;
    assign tag   = addr[15:6];
    assign index = addr[5:2];
    logic        valid      [1:0][15:0];
    logic        dirty      [1:0][15:0]; 
    logic [9:0]  tag_array  [1:0][15:0];
    logic [31:0] data_array [1:0][15:0];
    logic [15:0] rr_ptr;
    logic match0, match1;
    
    assign match0 = valid[0][index] && (tag_array[0][index] == tag);
    assign match1 = valid[1][index] && (tag_array[1][index] == tag);
    assign hit  = (read_en || write_en) ? (match0 || match1) : 1'b0;
    assign miss = (read_en || write_en) ? ~hit : 1'b0;

    always_comb begin
        data_out = 32'b0;
        if (read_en && hit) begin
            if (match0)      data_out = data_array[0][index];
            else if (match1) data_out = data_array[1][index];
        end
    end

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            for (int i = 0; i < 16; i++) begin
                valid[0][i] <= 0; valid[1][i] <= 0;
                dirty[0][i] <= 0; dirty[1][i] <= 0;
                tag_array[0][i] <= 0; tag_array[1][i] <= 0;
                data_array[0][i] <= 0; data_array[1][i] <= 0;
                rr_ptr[i] <= 0;
            end
            mem_write_req  <= 0;
            mem_write_data <= 0;
            mem_write_addr <= 0;
        end else begin
            mem_write_req <= 0;

            if (write_en) begin
                if (hit) begin
                    int way = match0 ? 0 : 1;
                    data_array[way][index] <= data_in;
                    if (write_through) begin
                        mem_write_req  <= 1;
                        mem_write_data <= data_in;
                        mem_write_addr <= addr;
                    end else begin
                        dirty[way][index] <= 1'b1; 
                    end
                end else begin
                    if (write_allocate) begin
                        logic replace_way = rr_ptr[index];
                        if (!write_through && valid[replace_way][index] && dirty[replace_way][index]) begin
                            mem_write_req  <= 1;
                            mem_write_data <= data_array[replace_way][index];
                            mem_write_addr <= {tag_array[replace_way][index], index, 2'b00};
                        end
                        valid[replace_way][index]      <= 1'b1;
                        tag_array[replace_way][index]  <= tag;
                        data_array[replace_way][index] <= data_in;
                        dirty[replace_way][index]      <= ~write_through; 
                        rr_ptr[index]                  <= ~rr_ptr[index]; 
                    end else begin
                        mem_write_req  <= 1;
                        mem_write_data <= data_in;
                        mem_write_addr <= addr;
                    end
                end
            end else if (read_en && miss) begin
                logic replace_way = rr_ptr[index];
                if (!write_through && valid[replace_way][index] && dirty[replace_way][index]) begin
                    mem_write_req  <= 1;
                    mem_write_data <= data_array[replace_way][index];
                    mem_write_addr <= {tag_array[replace_way][index], index, 2'b00};
                end
                valid[replace_way][index]      <= 1'b1;
                tag_array[replace_way][index]  <= tag;
                data_array[replace_way][index] <= data_in; 
                dirty[replace_way][index]      <= 1'b0;
                rr_ptr[index]                  <= ~rr_ptr[index];
            end
        end
    end
endmodule