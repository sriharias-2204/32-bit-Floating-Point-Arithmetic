// SRI HARI A S

module CSA_KSA_adder (
    input [3:0] A, B, C, D,
    output [5:0] Sum 
);
    wire [3:0] S1, C1;
    
    assign S1 = A ^ B ^ C;
    assign C1 = (A & B) | (B & C) | (A & C);

    wire [4:0] S2, C2;
    assign S2 = {1'b0, S1} ^ {C1, 1'b0} ^ {1'b0, D};
    assign C2 = ({1'b0, S1} & {C1, 1'b0}) | ({C1, 1'b0} & {1'b0, D}) | ({1'b0, S1} & {1'b0, D});

    kogge_stone_adder_6bit ksa (.A({1'b0, S2}),.B({C2, 1'b0}),.Sum(Sum)); 
endmodule

module kogge_stone_adder_6bit (
    input [5:0] A, B,
    output [5:0] Sum
);
    wire [5:0] g, p;
    wire [5:0] G_l1, P_l1, G_l2, P_l2, G_l3, P_l3;
    wire [5:0] carry;

    // Pre-processing
    assign g = A & B;
    assign p = A ^ B;

    // Level 1: Shift 1
    assign G_l1[0] = g[0];
    assign P_l1[0] = p[0];
    genvar i;
    generate
        for (i = 1; i < 6; i = i + 1) begin : stage1
            assign G_l1[i] = g[i] | (p[i] & g[i-1]);
            assign P_l1[i] = p[i] & p[i-1];
        end
    endgenerate

    // Level 2: Shift 2
    assign G_l2[1:0] = G_l1[1:0];
    assign P_l2[1:0] = P_l1[1:0];
    generate
        for (i = 2; i < 6; i = i + 1) begin : stage2
            assign G_l2[i] = G_l1[i] | (P_l1[i] & G_l1[i-2]);
            assign P_l2[i] = P_l1[i] & P_l1[i-2];
        end
    endgenerate

    // Level 3: Shift 4
    assign G_l3[3:0] = G_l2[3:0];
    assign P_l3[3:0] = P_l2[3:0];
    generate
        for (i = 4; i < 6; i = i + 1) begin : stage3
            assign G_l3[i] = G_l2[i] | (P_l2[i] & G_l2[i-4]);
            assign P_l3[i] = P_l2[i] & P_l2[i-4];
        end
    endgenerate

    assign carry = G_l3;
    assign Sum[0] = p[0]; // Since Cin = 0
    assign Sum[5:1] = p[5:1] ^ carry[4:0];
endmodule

/*module ripple_carry_adder (
    input [4:0] A, B, 
    input Cin,
    output [4:0] Sum
);
    wire [4:0] carry;

    full_adder FA0 (A[0], B[0], Cin, Sum[0], carry[0]);
    full_adder FA1 (A[1], B[1], carry[0], Sum[1], carry[1]);
    full_adder FA2 (A[2], B[2], carry[1], Sum[2], carry[2]);
    full_adder FA3 (A[3], B[3], carry[2], Sum[3], carry[3]);
    full_adder FA4 (A[4], B[4], carry[3], Sum[4], carry[4]); 

endmodule
*/