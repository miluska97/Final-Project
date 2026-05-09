// Module Name: FIR_mac.v
// Description: 
// Multiplies each signal sample by its filter coeffient 
// Add results to total repeating for every tap
// 
// Input:
// clk : 125 MHz system clock
// rst_n : Active _low senchronous reset
// clear : clear accumulator
// enable : Enable MAC operator
// acc_load : External load
// data_in : Delay sample
// coeff : from ROM
// acc_preload : 
//
// Output:
// accumulator : Accumulator result
// result : Rounded output
// overflow : Detention Flag
//
//======================================================================

`timescale 1ns / 1ps

module FIR_mac #(

    parameter DATA_WIDTH  = 16,   
    parameter COEFF_WIDTH = 16,
    parameter ACC_WIDTH   = 48    
  
  )
  (
  
     input wire clk,
     input wire rst_n,
     input wire clear,
     input wire enable,
     input wire acc_load,
     input wire signed [DATA_WIDTH -1:0] data_in,
     input wire signed [COEFF_WIDTH-1:0] coeff,
     input wire signed [ACC_WIDTH -1:0] acc_preload,
     output reg signed [ACC_WIDTH -1:0] accumulator,
     output wire signed [DATA_WIDTH -1:0] result,
     output wire overflow
    
  );
  
  wire signed [DATA_WIDTH + COEFF_WIDTH-1:0] product;
  wire signed [ACC_WIDTH -1:0] product_load;
  
  assign product = data_in * coeff;
  assign product_load = {{(ACC_WIDTH - DATA_WIDTH - COEFF_WIDTH){product[DATA_WIDTH+COEFF_WIDTH-1]}}, product};
  
    always @(posedge clk) begin
        if (!rst_n) begin
            accumulator <= {ACC_WIDTH{1'b0}};
        end else if (clear) begin
            accumulator <= {ACC_WIDTH{1'b0}};
        end else if (acc_load) begin
            accumulator <= acc_preload;
        end else if (enable) begin
            accumulator <= accumulator + product_load;
        end
    end
   
 localparam off_set = COEFF_WIDTH - 1;
 
 assign result = accumulator[off_set + DATA_WIDTH - 1 : off_set];
 
 assign overflow = (accumulator[ACC_WIDTH-1] !== accumulator[off_set + DATA_WIDTH - 1]);
 
 
 endmodule
 
  
