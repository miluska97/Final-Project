// Module Name: tb_FIR_accelerator.v
// Description: 
// Generates a memory that holds 8 recent samples
// eliminating old samples as new one come in
// 
// Input:
// clk : 
// rst_n : Active _low senchronous reset
// s_valid :  new sample 
// r_ready : Result sample
// 
// Output:
// s_ready : FSM new sample
// r_valid : valid result
// shift_en : shift delay
// count_sel_en : count address mux
// count_addr : current count to delay line
// coeff_addr : current count ro ROM
// mac_clear : reset accumulator
// mac_enable : enable accumulator
// state_out : FSM state
// count_out : counter
//
//======================================================================

`timescale 1ns / 1ps


module tb_FIR_accelerator();

    localparam DATA_WIDTH  = 16;
    localparam COEFF_WIDTH = 16;
    localparam ACC_WIDTH = 48;
    localparam N_COUNT = 8;
    localparam CLK_PERIOD = 20; 

    reg clk;
    reg rst_n;
    reg filter_sel;
    reg signed [DATA_WIDTH-1:0] sample_in;
    reg s_valid;
    wire s_ready;
    wire signed [DATA_WIDTH-1:0] result_out;
    wire r_valid;
    reg r_ready;
    wire overflow_flag;
    wire [1:0] state_out;
    
     FIR_accelerator #(
        .DATA_WIDTH (DATA_WIDTH),
        .COEFF_WIDTH (COEFF_WIDTH),
        .ACC_WIDTH (ACC_WIDTH),
        .N_COUNT (N_COUNT)
    ) uut (
        .clk (clk),
        .rst_n (rst_n),
        .filter_sel (filter_sel),
        .s_in (sample_in),
        .s_valid  (s_valid),
        .s_ready  (s_ready),
        .r_out (result_out),
        .r_valid (r_valid),
        .r_ready (r_ready),
        .overflow_flag (overflow_flag),
        .state_out (state_out)
    );
 
    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;
    
        initial begin
        rst_n <= 1'b0;
        filter_sel <= 1'b0;
        sample_in <= 0;
        s_valid <= 1'b0;
        r_ready <= 1'b0;
 
        repeat(4) @(posedge clk);
        rst_n <= 1'b1;
        repeat(2) @(posedge clk);
        
        
        filter_sel <= 1'b0;
 
        @(posedge clk); 
        while (!s_ready) @(posedge clk);
        sample_in <= 16'sh7FFF; 
        s_valid <= 1'b1;
        @(posedge clk); 
        s_valid <= 1'b0;
        while (!r_valid) @(posedge clk);
        r_ready <= 1'b1; 
        @(posedge clk); 
        r_ready <= 1'b0;
 
        @(posedge clk); 
        while (!s_ready) @(posedge clk);
        sample_in <= 16'sh0000; 
        s_valid <= 1'b1;
        @(posedge clk); 
        s_valid <= 1'b0;
        while (!r_valid) @(posedge clk);
        r_ready <= 1'b1; 
        @(posedge clk); 
        r_ready <= 1'b0;
 
        @(posedge clk);
         while (!s_ready) @(posedge clk);
        sample_in <= 16'sh0000; 
        s_valid <= 1'b1;
        @(posedge clk);
        s_valid <= 1'b0;
        while (!r_valid) @(posedge clk);
        r_ready <= 1'b1;
        @(posedge clk); 
        r_ready <= 1'b0; 
        
        
        filter_sel <= 1'b1;
 
        @(posedge clk); 
        while (!s_ready) @(posedge clk);
        sample_in <= 16'sh7FFF;
         s_valid <= 1'b1;
        @(posedge clk); 
        s_valid <= 1'b0;
        while (!r_valid) @(posedge clk);
        r_ready <= 1'b1; 
        @(posedge clk); r_ready <= 1'b0;
 
        @(posedge clk);
         while (!s_ready) @(posedge clk);
        sample_in <= 16'sh0000; 
        s_valid <= 1'b1;
        @(posedge clk);
         s_valid <= 1'b0;
        while (!r_valid) @(posedge clk);
        r_ready <= 1'b1; 
        @(posedge clk); 
        r_ready <= 1'b0;
 
        @(posedge clk); 
        while (!s_ready) @(posedge clk);
        sample_in <= 16'sh0000; 
        s_valid <= 1'b1;
        @(posedge clk); 
        s_valid <= 1'b0;
        while (!r_valid) @(posedge clk);
        r_ready <= 1'b1; 
        @(posedge clk); 
        r_ready <= 1'b0;
 
        filter_sel <= 1'b0;
 
        @(posedge clk);
         while (!s_ready) @(posedge clk);
        sample_in <= 16'sh0100; 
        s_valid <= 1'b1;
        @(posedge clk); 
        s_valid <= 1'b0;
        while (!r_valid) @(posedge clk);
        r_ready <= 1'b1; 
        @(posedge clk); 
        r_ready <= 1'b0;
 
        @(posedge clk);
         while (!s_ready) @(posedge clk);
        sample_in <= 16'sh0100;
         s_valid <= 1'b1;
        @(posedge clk);
         s_valid <= 1'b0;
        while (!r_valid) @(posedge clk);
        r_ready <= 1'b1;
        @(posedge clk); 
        r_ready <= 1'b0;
        
        filter_sel <= 1'b1;
 
        @(posedge clk);
         while (!s_ready) @(posedge clk);
        sample_in <= 16'sh0100; 
        s_valid <= 1'b1;
        @(posedge clk); 
        s_valid <= 1'b0;
        while (!r_valid) @(posedge clk);
        r_ready <= 1'b1; 
        @(posedge clk); 
        r_ready <= 1'b0;
 
        @(posedge clk); 
        while (!s_ready) @(posedge clk);
        sample_in <= 16'sh0100;
         s_valid <= 1'b1;
        @(posedge clk);
         s_valid <= 1'b0;
        while (!r_valid) @(posedge clk);
        r_ready <= 1'b1; 
        @(posedge clk);
        r_ready <= 1'b0;
        
          repeat(4) @(posedge clk);
          #1000;
        $finish;
    end
 
endmodule

