// SRI HARI A S

module addsub(
    input  logic [31:0] A,    
    input  logic [31:0] B,    
    input  logic op,          
    output logic [31:0] result);

    logic sign_A, sign_B, sign_res;
    logic [7:0] exponent_A, exponent_B, exponent_res;
    logic [23:0] mantissa_A, mantissa_B, mantissa_res;
    logic [24:0] mantissa_temp;
    logic [7:0] exp_diff;
    int i;  
    int shift_count;
    bit found_one;

    always_comb begin
        sign_A = A[31];
        sign_B = B[31]^op; 
        exponent_A = A[30:23];
        exponent_B = B[30:23];
        mantissa_A = {1'b1, A[22:0]};
        mantissa_B = {1'b1, B[22:0]};

        if (A == 0) begin
	  if (B==0)
		result = 32'd0;
	  else
            result = {sign_B, exponent_B, B[22:0]};
        end
        if (B == 0) begin
            result = A;
        end

        if (exponent_A > exponent_B) begin
            exp_diff = exponent_A - exponent_B;
            mantissa_B = mantissa_B >> exp_diff; 
            exponent_res = exponent_A;
        end else begin
            exp_diff = exponent_B - exponent_A;
            mantissa_A = mantissa_A >> exp_diff;
            exponent_res = exponent_B;
        end

        if (sign_A == sign_B) begin
            mantissa_temp = mantissa_A + mantissa_B; 
            sign_res = sign_A;
        end else begin
            if (mantissa_A >= mantissa_B) begin
                mantissa_temp = mantissa_A - mantissa_B;
                sign_res = sign_A;
            end else begin
                mantissa_temp = mantissa_B - mantissa_A;
                sign_res = sign_B;
            end
        end

        if (mantissa_temp[24]) begin
            mantissa_res = mantissa_temp[24:1];
            exponent_res = exponent_res + 1;   
        end else begin
            mantissa_res = mantissa_temp[23:0];
            shift_count = 0;
            found_one = 0; 

            for (i = 23; i >= 0; i = i - 1) begin
                if (!found_one) begin  
                    if (mantissa_res[i] == 1) begin
                        found_one = 1; 
                    end else begin
                        shift_count = shift_count + 1; 
                    end
                end
            end

            if (shift_count > 0 && exponent_res > shift_count) begin
                mantissa_res = mantissa_res << shift_count;  
                exponent_res = exponent_res - shift_count;
            end
        end

        result = {sign_res, exponent_res[7:0], mantissa_res[22:0]};
    end
endmodule




