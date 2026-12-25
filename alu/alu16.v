`timescale 1ns/1ps
module alu16(input [15:0] a, b, input [2:0] op,
             output reg [15:0] y, output reg carry, overflow,
             output zero, negative);
  assign zero = (y == 0);
  assign negative = y[15];
  always @* begin
    carry = 0;
    overflow = 0;
    case (op)
      0: begin
        {carry,y} = {1'b0,a} + {1'b0,b};
        overflow = (a[15] == b[15]) && (y[15] != a[15]);
      end
      1: begin
        y = a - b;
        carry = (a >= b); // No borrow
        overflow = (a[15] != b[15]) && (y[15] != a[15]);
      end
      2: y = a & b;
      3: y = a | b;
      4: y = a ^ b;
      5: y = ~a;
      6: {carry,y} = {a,1'b0};
      7: {y,carry} = {1'b0,a};
      default: y = 16'hxxxx;
    endcase
  end
endmodule
