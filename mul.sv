//SRI HARI A S

module mul(
    input  logic [31:0] A,
    input  logic [31:0] B,
    output logic [31:0] result);

    logic sign_A, sign_B, sign_res;
    logic [7:0] exponent_A, exponent_B;
    logic [8:0] exponent_temp;     
    logic [7:0] exponent_res;     
    logic [23:0] mantissa_A, mantissa_B;
    logic [47:0] mantissa_product;
    logic [22:0] final_mantissa;

    always_comb begin
        sign_A = A[31];
        sign_B = B[31];
        sign_res = sign_A ^ sign_B;

        exponent_A = A[30:23];
        exponent_B = B[30:23];

        mantissa_A = (exponent_A != 0) ? {1'b1, A[22:0]} : {1'b0, A[22:0]};
        mantissa_B = (exponent_B != 0) ? {1'b1, B[22:0]} : {1'b0, B[22:0]};
        mantissa_product = mantissa_A * mantissa_B;

        exponent_temp = (exponent_A + exponent_B) - 127;

        if (A == 32'd0 || B == 32'd0) begin
            result = 32'd0; 
        end
        else if (exponent_temp >= 9'd254) begin
            result = {sign_res, 8'hFF, 23'd0}; // Overflow 
        end
        else if (exponent_temp <= 0) begin
            result = {sign_res, 8'd0, 23'd0};  // Underflow 
        end
        else begin
            if (mantissa_product[47]) begin
                final_mantissa = mantissa_product[46:24];
                exponent_res = exponent_temp + 1;
            end else begin
                final_mantissa = mantissa_product[45:23];
                exponent_res = exponent_temp;
            end

            result = {sign_res, exponent_res, final_mantissa};
        end
    end
endmodule

