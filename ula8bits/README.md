# Trabalho final — ULA de 8 bits

José Adriano Filho · Arquitetura ASIC e FPGA · CI Inovador 2

## Operações

`A` e `B` são operandos de 8 bits sem sinal. A ULA é combinacional e `F` conserva os 8 bits menos significativos do resultado, inclusive em caso de estouro ou subtração abaixo de zero.

| S | Aritmético (M=0) | Lógico (M=1) |
| --- | --- | --- |
| 000 | A + B | ~A |
| 001 | A − B | NOR |
| 010 | A × B | NAND |
| 011 | A ÷ B | XNOR |
| 100 | A − 1 | AND |
| 101 | B − 1 | OR |
| 110 | A + (~B) | XOR |
| 111 | (~A) + B | ~B |

A divisão devolve o quociente inteiro. Quando `B = 0`, o resultado é `F = 8'h00`. O operador `~` inverte cada bit do operando. Por exemplo, com `A = 10`, `B = 3` e `M:S = 0:110`, o resultado é `10 + 252 = 262`, que resulta em `F = 6` após o truncamento.

## Estrutura

| Caminho | Conteúdo |
| --- | --- |
| `frontend/ula8bits.sv` | RTL da ULA |
| `simulation/ula8bits_tb.sv` | Testbench autocheck para RTL e netlists |
| `simulation/run.tcl`, `simulation/waves.tcl` | Execução Xcelium e gravação opcional em SHM |
| `constraints/ula8bits.sdc` | Clock virtual e restrições de I/O da ULA combinacional |
| `technology/paths.sh` | Configuração dos arquivos tecnológicos |
| `sintese_45nm.tcl`, `sintese_180nm.tcl`, `sintese.tcl` | Entradas por tecnologia e fluxo comum do Genus |
| `run_simulacao.sh`, `run_sintese.sh` | Scripts executados a partir da raiz |
| `backend/` | Gerado durante as execuções, com resultados separados por tecnologia e etapa |

## Pré-requisitos

Linux com Bash, Cadence Genus (referência do laboratório: 23.18-s043_1) e Xcelium (referência: 24.09-s001) disponíveis no PATH. O SimVision é usado somente com `--gui`.

Para cada tecnologia, obtenha o arquivo Liberty (`.lib`) e o modelo comportamental Verilog das mesmas células. Para 45 nm, use a biblioteca GPDK045 do laboratório. Para 180 nm, use a biblioteca de 180 nm fornecida no curso. Os arquivos tecnológicos dependem da instalação do laboratório e precisam ser adicionados antes da entrega quando sua distribuição for autorizada. A tecnologia de 180 nm pode ser substituída por outra tecnologia distinta se o laboratório assim orientar, ajustando o nome e a documentação.

O projeto busca `technology/45nm/cells.lib`, `technology/45nm/cells.v`, `technology/180nm/cells.lib` e `technology/180nm/cells.v` por padrão. Para usar os arquivos no local em que estão instalados, ajuste os quatro caminhos abaixo com os nomes reais, mantendo a correspondência entre a Liberty e o modelo de cada biblioteca.

```bash
export LIB_45NM=/caminho/45nm/cells.lib
export MODELOS_45NM=/caminho/45nm/cells.v
export LIB_180NM=/caminho/180nm/cells.lib
export MODELOS_180NM=/caminho/180nm/cells.v
chmod +x run_simulacao.sh run_sintese.sh
```

Se o modelo oficial precisar de arquivos incluídos ou definições do fabricante, use o modelo conforme a configuração do laboratório e acrescente os argumentos correspondentes à chamada de `xrun` em `run_simulacao.sh`.

## Simulação RTL

```bash
./run_simulacao.sh rtl --exaustivo
./run_simulacao.sh rtl --gui
```

Com `--exaustivo` são 1.048.576 verificações (16 operações × 256 valores de A × 256 valores de B). Sem essa opção são 1.600 verificações dirigidas, com zero, máximos, estouro, subtração abaixo de zero, divisão com resto e padrões alternados. Use `--waves` para gerar SHM sem abrir a interface. A abertura no SimVision usa a bateria dirigida no exemplo acima para facilitar a leitura.

## Síntese nas duas tecnologias

```bash
./run_sintese.sh 45nm
./run_sintese.sh 180nm
```

Em `backend/synthesis/<tecnologia>/`, consulte:

- `reports/ula8bits_area.rpt` para área, `reports/ula8bits_power.rpt` para potência e `reports/ula8bits_gates.rpt` para as células mapeadas.
- `deliverables/ula8bits_sintetizado.v` para a netlist.
- `work/` para os logs do Genus.

O SDC estabelece um clock **virtual** de 10 MHz (período de 100.000 ps no fluxo Genus do laboratório), com atrasos externos de entrada e saída iguais a zero. A porta de clock inexiste no RTL. Para comparar os relatórios, registre a biblioteca, o canto PVT, as unidades de área e potência e as hipóteses que o Genus usou para atividade de comutação. A potência deste fluxo é uma estimativa sem vetores de atividade medidos do testbench.

## Simulação funcional em nível de portas

```bash
./run_simulacao.sh 45nm
./run_simulacao.sh 180nm
```

Cada execução compila a netlist da tecnologia, os modelos Verilog das células e o mesmo testbench usado no RTL. O teste funcional roda sem anotação SDF. Os modelos devem ser adequados à simulação funcional e a saída deve se estabilizar dentro da janela de 10 ns do testbench. A opção `--exaustivo` também está disponível para portas.

## Verificação

Consulte `backend/simulation/<alvo>/logs/` para o alvo `rtl`, `45nm` ou `180nm`. Uma execução aprovada imprime a contagem de testes, `Erros encontrados: 0` e `SIMULACAO CONCLUIDA COM SUCESSO`. Uma divergência mostra o modo, a seleção, os operandos e os valores esperado e obtido para os primeiros 20 erros. O testbench conta todas as divergências e encerra com `$fatal` se houver erro.

O RTL foi verificado no Verilator em modo dirigido (1.600 testes) e exaustivo (1.048.576 testes), ambos com zero erros. A execução de Genus e Xcelium continua pendente no ambiente do laboratório.
