// SRI HARI A S

module CSA_tb;
reg [3:0] A,B,C,D;
wire [5:0] Sum;

CSA_KSA_adder uut(.A(A),.B(B),.C(C),.D(D),.Sum(Sum));

initial begin
#10 A=4'd0;B=4'd0;C=4'd1;D=4'd3;
#10 A=4'd2;B=4'd6;C=4'd1;D=4'd3;
#10;
$finish;
end
endmodule
