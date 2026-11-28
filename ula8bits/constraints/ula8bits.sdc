# Clock virtual de 10 MHz para referência de I/O e estimativa de potência.
# Genus interpreta estes valores em ps no ambiente padrão do laboratório.
create_clock -name clk_virtual -period 100000
set_input_delay -clock clk_virtual 0 [all_inputs]
set_output_delay -clock clk_virtual 0 [all_outputs]
