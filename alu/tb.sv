`timescale 1ns/1ps
module tb;
  reg [15:0] a,b;
  reg [2:0] op;
  wire [15:0] y;
  wire c,v,z,n;
  alu16 dut(a,b,op,y,c,v,z,n);
  task check(input [2:0] code, input [15:0] x,w,expected, input carry,ov);
    begin
      a=x; b=w; op=code; #1;
      if ({y,c,v,z,n} !== {expected,carry,ov,(expected==0),expected[15]})
        $fatal(1,"op=%d a=%h b=%h y=%h flags=%b",op,a,b,y,{c,v,z,n});
    end
  endtask
  initial begin
    check(0,'hffff,1,0,1,0);
    check(0,'h7fff,1,'h8000,0,1);
    check(1,0,1,'hffff,0,0);
    check(1,'h8000,1,'h7fff,1,1);
    check(1,42,42,0,1,0);
    check(2,'hf0,'h55,'h50,0,0);
    check(3,'hf0,'h55,'hf5,0,0);
    check(4,'hf0,'h55,'ha5,0,0);
    check(5,'hff,0,'hff00,0,0);
    check(6,'h8001,0,2,1,0);
    check(7,'h8001,0,'h4000,1,0);
    $display("PASS: 11 vectors");
    $finish;
  end
endmodule
