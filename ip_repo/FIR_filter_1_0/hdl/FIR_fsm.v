// Module Name: FIR_fsm.v
// Description: 
// Main module that goes to 4 stages in order to create
// the sample count needed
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

module FIR_fsm #(
    parameter N_COUNT = 8,
    parameter ADDR_WIDTH = $clog2(N_COUNT)
)(

    input wire clk,
    input wire rst_n,
    input wire s_valid,
    input wire r_ready,
    output reg s_ready,
    output reg r_valid,
    output reg shift_en,
    output reg count_sel_en,
    output reg [ADDR_WIDTH-1:0] count_addr,
    output reg [ADDR_WIDTH-1:0] coeff_addr,
    output reg mac_clear,
    output reg mac_enable,
    output wire [1:0] state_out,
    output wire [ADDR_WIDTH-1:0] count_out
    
  );
  
   localparam [1:0]
        S_IDLE    = 2'b00,
        S_LOAD    = 2'b01,
        S_COMPUTE = 2'b10,
        S_OUTPUT  = 2'b11;
 
    reg [1:0] state;
    reg [1:0] next_state;
    reg [ADDR_WIDTH:0] count;   
    
    
    always @(posedge clk) begin
        if (!rst_n)
            state <= S_IDLE;
        else
            state <= next_state;
    end
    
    always @(posedge clk) begin
        if (!rst_n) begin
            count <= {(ADDR_WIDTH+1){1'b0}};
        end else begin
            case (state)
                S_LOAD:    count <= {(ADDR_WIDTH+1){1'b0}}; 
                S_COMPUTE: count <= count + 1'b1;
                default:   count <= {(ADDR_WIDTH+1){1'b0}};
            endcase
        end
    end
  
  always @(*) begin
        next_state = state; 
 
        case (state)
            S_IDLE: begin
                if (s_valid)
                    next_state = S_LOAD;
            end
 
            S_LOAD: begin
              
                next_state = S_COMPUTE;
            end
 
            S_COMPUTE: begin
                
                if (count == N_COUNT - 1)
                    next_state = S_OUTPUT;
            end
 
            S_OUTPUT: begin
                
                if (r_ready)
                    next_state = S_IDLE;
            end
 
            default: next_state = S_IDLE;
        endcase
    end
    
      always @(posedge clk) begin
        if (!rst_n) begin
            s_ready <= 1'b1;  
            r_valid <= 1'b0;
            shift_en     <= 1'b0;
            count_sel_en   <= 1'b0;
            count_addr     <= {ADDR_WIDTH{1'b0}};
            coeff_addr   <= {ADDR_WIDTH{1'b0}};
            mac_clear    <= 1'b0;
            mac_enable   <= 1'b0;
        end else begin
           
            shift_en   <= 1'b0;
            mac_clear  <= 1'b0;
            mac_enable <= 1'b0;
            r_valid <= 1'b0;
            s_ready <= 1'b0;
 
            case (next_state)
                S_IDLE: begin
                    s_ready <= 1'b1;
                    count_sel_en   <= 1'b0;
                end
 
                S_LOAD: begin
                    shift_en   <= 1'b1;   
                    mac_clear  <= 1'b1;   
                    count_addr   <= {ADDR_WIDTH{1'b0}};
                    coeff_addr <= {ADDR_WIDTH{1'b0}};
                    count_sel_en <= 1'b1;
                end
 
                S_COMPUTE: begin
                    mac_enable <= 1'b1;
                    count_sel_en <= 1'b1;
                    
                    count_addr   <= count[ADDR_WIDTH-1:0];
                    coeff_addr <= count[ADDR_WIDTH-1:0];
                end
 
                S_OUTPUT: begin
                    r_valid <= 1'b1;
                    count_sel_en   <= 1'b0;
                end
            endcase
        end
    end
  
  
    assign state_out = state;
    assign count_out = count[ADDR_WIDTH-1:0];
  
  
endmodule


