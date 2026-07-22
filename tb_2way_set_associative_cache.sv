// ABDUL RAFAY
// PSEB USTP INSPIRE SESSION
// SIR SYED UNIVERSITY OF ENGINEERING & TECHNOLOGY
// WEEK # 03 (RTL)
// TEST BECH FOR 2-WAY SET-ASSOCIATIVE CACHE
module tb_cache_2way();
    logic        clk;
    logic        reset;
    logic [15:0] addr;
    logic [31:0] data_in;
    logic        read_en;
    logic        write_en;
    logic        write_through;
    logic        write_allocate;
    logic [31:0] data_out;
    logic        hit;
    logic        miss;
    logic        mem_write_req;
    logic [31:0] mem_write_data;
    logic [15:0] mem_write_addr;
    cache_2way dut (.*);
    always #5 clk = ~clk;
    initial begin
        clk = 0; reset = 1;
        addr = 0; data_in = 0;
        read_en = 0; write_en = 0;
        write_through = 0; write_allocate = 1;
        #15 reset = 0;
        $display("--- Starting Cache Tests ---");
        #10 addr = 16'h0120; data_in = 32'hAAAA_BBBB; read_en = 1; 
        #10 read_en = 0;
        #10 addr = 16'h0120; read_en = 1;
        #10 read_en = 0;
        #10 write_through = 0; write_allocate = 1;
        #10 addr = 16'h0120; data_in = 32'hCCCC_DDDD; write_en = 1;
        #10 write_en = 0;
        #10 addr = 16'h0220; data_in = 32'h1111_2222; write_en = 1; 
        #10 write_en = 0;
        #10 write_allocate = 0;
        #10 addr = 16'h0320; data_in = 32'h9999_8888; write_en = 1; 
        #10 write_en = 0;
        #10 write_allocate = 1;
        #10 addr = 16'h0420; data_in = 32'hEEEE_FFFF; read_en = 1;
        #10 read_en = 0;
        #30 $display("--- Simulation Complete ---");
        $finish;
    end
endmodule