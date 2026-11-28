module ula8bits (
    input  logic [7:0] A, B,
    input  logic       M,
    input  logic [2:0] S,
    output logic [7:0] F
);
    // A atribuição a F conserva os oito bits menos significativos.
    always_comb begin
        case ({M, S})
            4'b0_000: F = A + B;
            4'b0_001: F = A - B;
            4'b0_010: F = A * B;
            4'b0_011: F = (B == 8'd0) ? 8'd0 : A / B;
            4'b0_100: F = A - 8'd1;
            4'b0_101: F = B - 8'd1;
            4'b0_110: F = A + (~B);
            4'b0_111: F = (~A) + B;
            4'b1_000: F = ~A;
            4'b1_001: F = ~(A | B);
            4'b1_010: F = ~(A & B);
            4'b1_011: F = ~(A ^ B);
            4'b1_100: F = A & B;
            4'b1_101: F = A | B;
            4'b1_110: F = A ^ B;
            4'b1_111: F = ~B;
            default:  F = 8'd0;
        endcase
    end
endmodule
