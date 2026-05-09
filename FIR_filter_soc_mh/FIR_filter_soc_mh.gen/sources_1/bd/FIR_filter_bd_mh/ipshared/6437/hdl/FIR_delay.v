// Module Name: FIR_delay.v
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

module FIR_delay #(

    parameter DATA_WIDTH = 16,   
    parameter N_COUNT = 8     
)(
    input wire clk,
    input wire rst_n,
    input wire signed [DATA_WIDTH-1:0] s_in, 
    input wire [$clog2(N_COUNT)-1:0] count_addr,   
    input wire shift_en,
    input wire count_sel_en,
    output wire signed [DATA_WIDTH-1:0] count_out

    );
  
    reg signed [DATA_WIDTH-1:0] delay_reg [0:N_COUNT-1];
 
    integer i;  
    
    always @(posedge clk) begin
        if (!rst_n) begin
            for (i = 0; i < N_COUNT; i = i + 1) begin
                delay_reg[i] <= {DATA_WIDTH{1'b0}};
            end
        end else if (shift_en) begin
             delay_reg[0] <= s_in;
            for (i = 1; i < N_COUNT; i = i + 1) begin
                delay_reg[i] <= delay_reg[i-1];
            end
        end
        
    end
    
     assign count_out = count_sel_en ? delay_reg[count_addr] : {DATA_WIDTH{1'b0}};
    
    
endmodule
