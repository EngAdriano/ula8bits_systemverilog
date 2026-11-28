
# ==========================================
# Automacao de formas de onda - Xcelium
# ==========================================

# Receber o nome do testbench
if {![info exists ::env(TOP_TB)]} {
    error "Variavel TOP_TB nao definida"
}

set top_tb $::env(TOP_TB)

# Criar banco SHM
database -open waves -into waves.shm -default

# Registrar todos os sinais da hierarquia
probe -create $top_tb -depth all -all

puts "=================================="
puts " TESTBENCH: $top_tb"
puts " REGISTRO DE ONDAS CONFIGURADO"
puts " INICIANDO SIMULACAO"
puts "=================================="

# Executar simulacao
run

# Encerrar simulador
exit


