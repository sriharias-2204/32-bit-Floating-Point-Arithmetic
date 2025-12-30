`timescale 1ns/1ps

// SRI HARI A S

module Wallace_Tree_Multiplier_tb;

    reg signed [3:0] A, B;
    wire signed [7:0] Product;

    Wallace_Tree_Multiplier uut (.A(A),.B(B),.Product(Product));

    initial begin
        $monitor("%0t | %b | %b | %b | %b", $time, A, B, Product, A * B);

        A = 4'b0011; B = 4'b0010; #10; // 3 * 2 = 6
        A = 4'b1010; B = 4'b0011; #10; // -6 * 3 = -18
        A = 4'b1100; B = 4'b1100; #10; // -4 * -4 = 16
        A = 4'b1111; B = 4'b0001; #10; // -1 * 1 = -1
        A = 4'b0101; B = 4'b0101; #100; // 5 * 5 = 25
        $finish;
    end

endmodule

