`timescale 1ns/1ps

// SRI HARI A S

module Wallace_Tree_Multiplier (
    input  signed [3:0] A, B,  
    output signed [7:0] Product 
);
  // Partial Product Generation (Baugh-Wooley Precise Logic)
    wire [7:0] p0, p1, p2, p3;

    assign p0 = {4'b0000, !(A[0] & B[3]), (A[0] & B[2]), (A[0] & B[1]), (A[0] & B[0])};
    assign p1 = {3'b000, !(A[1] & B[3]), (A[1] & B[2]), (A[1] & B[1]), (A[1] & B[0]), 1'b0};
    assign p2 = {2'b00, !(A[2] & B[3]), (A[2] & B[2]), (A[2] & B[1]), (A[2] & B[0]), 2'b00};
    assign p3 = {(A[3] & B[3]), !(A[3] & B[2]), !(A[3] & B[1]), !(A[3] & B[0]), 3'b000};

    wire [7:0] bw_constant = 8'b10010000;
    
    wire [7:0] s1, c1, s2, c2, s3, c3;

    // Level 1: Reduce p0, p1, p2
    Carry_Save_Adder CSA1 (.A(p0), .B(p1), .C(p2), .Sum(s1), .Carry(c1));
    // Level 2: Reduce s1, (c1 shifted), and p3
    Carry_Save_Adder CSA2 (.A(s1), .B({c1[6:0], 1'b0}), .C(p3), .Sum(s2), .Carry(c2));
    // Level 3: Reduce s2, (c2 shifted), and the BW Constant
    Carry_Save_Adder CSA3 (.A(s2), .B({c2[6:0], 1'b0}), .C(bw_constant), .Sum(s3), .Carry(c3));
    // Final Stage: KSA
    wire [7:0] ksa_op_b = {c3[6:0], 1'b0};
    kogge_stone_8bit KSA_Final (.A(s3), .B(ksa_op_b),.Sum(Product));

endmodule

module Carry_Save_Adder (
    input  [7:0] A, B, C,
    output [7:0] Sum, Carry
);
    assign Sum   = A ^ B ^ C;
    assign Carry = (A & B) | (B & C) | (A & C);
endmodule

module kogge_stone_8bit (
    input  [7:0] A, B,
    output [7:0] Sum
);
    wire [7:0] g0, p0; 
    wire [7:0] g1, p1; 
    wire [7:0] g2, p2;
    wire [7:0] g3, p3;
    wire [7:0] carry;

    assign g0 = A & B;
    assign p0 = A ^ B;

    assign g1[0] = g0[0];
    assign p1[0] = p0[0];
    genvar i;
    generate
        for (i = 1; i < 8; i = i + 1) begin : stage1
            assign g1[i] = g0[i] | (p0[i] & g0[i-1]);
            assign p1[i] = p0[i] & p0[i-1];
        end
    endgenerate

    assign g2[1:0] = g1[1:0];
    assign p2[1:0] = p1[1:0];
    generate
        for (i = 2; i < 8; i = i + 1) begin : stage2
            assign g2[i] = g1[i] | (p1[i] & g1[i-2]);
            assign p2[i] = p1[i] & p1[i-2];
        end
    endgenerate

    assign g3[3:0] = g2[3:0];
    assign p3[3:0] = p2[3:0];
    generate
        for (i = 4; i < 8; i = i + 1) begin : stage3
            assign g3[i] = g2[i] | (p2[i] & g2[i-4]);
            assign p3[i] = p2[i] & p2[i-4];
        end
    endgenerate

    assign carry = g3;
    assign Sum[0] = p0[0];
    assign Sum[7:1] = p0[7:1] ^ carry[6:0];

endmodule
