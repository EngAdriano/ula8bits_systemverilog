`timescale 1ns/1ps

module ula8bits_tb;
    logic [7:0] A, B, F;
    logic M;
    logic [2:0] S;
    int testes = 0;
    int erros = 0;
    int casos [0:9] = '{0, 1, 2, 3, 15, 16, 85, 128, 170, 255};

    ula8bits dut (.A(A), .B(B), .M(M), .S(S), .F(F));

    function automatic logic [7:0] referencia(
        input bit modo, input int seletor, a, b
    );
        int resultado;
        if (modo) begin
            case (seletor)
                0: resultado = a ^ 255;
                1: resultado = 255 - (a | b);
                2: resultado = 255 - (a & b);
                3: resultado = 255 - (a ^ b);
                4: resultado = a & b;
                5: resultado = a | b;
                6: resultado = a ^ b;
                7: resultado = b ^ 255;
                default: resultado = 0;
            endcase
        end else begin
            case (seletor)
                0: resultado = a + b;
                1: resultado = a - b;
                2: resultado = a * b;
                3: resultado = (b == 0) ? 0 : (a - (a % b)) / b;
                4: resultado = a - 1;
                5: resultado = b - 1;
                6: resultado = a + 255 - b;
                7: resultado = 255 - a + b;
                default: resultado = 0;
            endcase
        end
        return resultado[7:0];
    endfunction

    task automatic verificar(input bit modo, input int seletor, a, b);
        logic [7:0] esperado;
        A = a[7:0];
        B = b[7:0];
        M = modo;
        S = seletor[2:0];
        esperado = referencia(modo, seletor, a, b);
        #10;
        testes++;
        if (F !== esperado) begin
            erros++;
            if (erros <= 20)
                $display("ERRO M=%b S=%b A=%02h B=%02h esperado=%02h obtido=%02h",
                         M, S, A, B, esperado, F);
        end
    endtask

    initial begin
        for (int modo = 0; modo < 2; modo++) begin
            for (int seletor = 0; seletor < 8; seletor++) begin
                if ($test$plusargs("exaustivo")) begin
                    for (int a = 0; a < 256; a++)
                        for (int b = 0; b < 256; b++)
                            verificar(modo[0], seletor, a, b);
                end else begin
                    foreach (casos[i])
                        foreach (casos[j])
                            verificar(modo[0], seletor, casos[i], casos[j]);
                end
            end
        end

        $display("Testes executados: %0d", testes);
        $display("Erros encontrados: %0d", erros);
        if (erros != 0)
            $fatal(1, "SIMULACAO FALHOU");
        $display("SIMULACAO CONCLUIDA COM SUCESSO");
        $finish;
    end
endmodule
