// Module Name: FIR_rom.v
// Description: 
// A list of fixed numbers stores in memory
// storage and lookup
// 
// Input:
// clk : 
// rst_n : Active _low senchronous reset
// addr : clear accumulator
// filter_sel : filter passed
//
// Output:
// coeff_out : External load
//======================================================================

`timescale 1ns / 1ps

module FIR_rom #(

    parameter N_COUNT = 8,
    parameter ADDR_WIDTH   = $clog2(N_COUNT),
    parameter COEFF_WIDTH = 16

    
  )(
     
     input wire clk,
     input wire rst_n,
     input wire [ADDR_WIDTH-1:0] addr, 
     input wire filter_sel,
     output reg signed [COEFF_WIDTH-1:0] coeff_out
 
    );
    

    
 always @(posedge clk) begin
    if (!rst_n)
        coeff_out <= {COEFF_WIDTH{1'b0}};
    else if (filter_sel == 1'b0) begin
        case (addr)
            3'd0: coeff_out <= 16'sh03D3;
            3'd1: coeff_out <= 16'shF910;
            3'd2: coeff_out <= 16'sh0000;
            3'd3: coeff_out <= 16'sh3B37;
            3'd4: coeff_out <= 16'sh3B37;
            3'd5: coeff_out <= 16'sh0000;
            3'd6: coeff_out <= 16'shF910;
            3'd7: coeff_out <= 16'sh03D3;
            default: coeff_out <= {COEFF_WIDTH{1'b0}};
        endcase
    end else begin
        case (addr)
            3'd0: coeff_out <= 16'shFC2D;
            3'd1: coeff_out <= 16'sh06F0;
            3'd2: coeff_out <= 16'sh0000;
            3'd3: coeff_out <= 16'shC4C9;
            3'd4: coeff_out <= 16'sh44C9;
            3'd5: coeff_out <= 16'sh0000;
            3'd6: coeff_out <= 16'sh06F0;
            3'd7: coeff_out <= 16'shFC2D;
            default: coeff_out <= {COEFF_WIDTH{1'b0}};
        endcase
    end
end

endmodule
