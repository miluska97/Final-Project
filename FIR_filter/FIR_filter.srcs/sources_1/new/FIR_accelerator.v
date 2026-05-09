// Module Name: FIR_accelerator.v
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

module FIR_accelerator #(

    parameter DATA_WIDTH  = 16,
    parameter COEFF_WIDTH = 16,
    parameter ACC_WIDTH = 48,
    parameter N_COUNT = 8
)(
    input  wire clk,
    input  wire rst_n,
    input  wire filter_sel,
    input  wire signed [DATA_WIDTH-1:0] s_in,
    input  wire s_valid,
    output wire s_ready,
    output wire signed [DATA_WIDTH-1:0] r_out,
    output wire r_valid,
    input  wire r_ready,
    output wire overflow_flag,
    output wire [1:0] state_out,
    output wire [$clog2(N_COUNT)-1:0] count_out
);

localparam ADDR_WIDTH = $clog2(N_COUNT);

    wire shift_en;
    wire count_sel_en;
    wire [ADDR_WIDTH-1:0] count_addr;
    wire [ADDR_WIDTH-1:0] coeff_addr;
    wire mac_clear;
    wire mac_enable;
 
    wire signed [DATA_WIDTH-1:0] count_data;
    wire signed [COEFF_WIDTH-1:0]coeff_data;
    wire signed [ACC_WIDTH-1:0] accumulator;
    wire signed [DATA_WIDTH-1:0] tap_data;
    
    
    FIR_fsm #(
        .N_COUNT    (N_COUNT),
        .ADDR_WIDTH (ADDR_WIDTH)
    ) u_fsm (
        .clk (clk),
        .rst_n (rst_n),
        .s_valid (s_valid),
        .r_ready (r_ready),
        .s_ready (s_ready),
        .r_valid (r_valid),
        .shift_en (shift_en),
        .count_sel_en (count_sel_en),
        .count_addr (count_addr),
        .coeff_addr (coeff_addr),
        .mac_clear (mac_clear),
        .mac_enable (mac_enable),
        .state_out (state_out),
        .count_out (count_out)
    );
    
    
   FIR_delay #(
        .DATA_WIDTH (DATA_WIDTH),
        .N_COUNT (N_COUNT)
    ) u_delay (
        .clk (clk),
        .rst_n (rst_n),
        .s_in (s_in),
        .count_addr (count_addr),
        .shift_en (shift_en),
        .count_sel_en (count_sel_en),
        .count_out (tap_data)
    );
    
  
    FIR_rom #(
        .N_COUNT (N_COUNT),
        .ADDR_WIDTH (ADDR_WIDTH),
        .COEFF_WIDTH (COEFF_WIDTH)
    ) u_rom (
        .clk (clk),
        .rst_n (rst_n),
        .addr (coeff_addr),
        .filter_sel (filter_sel),
        .coeff_out  (coeff_data)
    );
    
    
    FIR_mac #(
        .DATA_WIDTH  (DATA_WIDTH),
        .COEFF_WIDTH (COEFF_WIDTH),
        .ACC_WIDTH (ACC_WIDTH)
    ) u_mac (
        .clk (clk),
        .rst_n (rst_n),
        .clear (mac_clear),
        .enable (mac_enable),
        .acc_load (1'b0),
        .data_in (tap_data),
        .coeff (coeff_data),
        .acc_preload ({ACC_WIDTH{1'b0}}),
        .accumulator (accumulator),
        .result (r_out),
        .overflow (overflow_flag)
    );
    
endmodule
