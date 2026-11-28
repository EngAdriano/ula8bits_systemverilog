#!/usr/bin/env bash
set -euo pipefail

projeto="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$projeto"

case "${1:-}" in
    rtl|45nm|180nm) alvo="$1"; shift ;;
    *) echo "Uso: $0 {rtl|45nm|180nm} [--waves|--gui] [--exaustivo]" >&2; exit 2 ;;
esac

tcl=run.tcl
gui=0
opcoes=()
while (( $# )); do
    case "$1" in
        --waves) tcl=waves.tcl ;;
        --gui) tcl=waves.tcl; gui=1 ;;
        --exaustivo) opcoes+=(+exaustivo) ;;
        *) echo "Opção inválida: $1" >&2; exit 2 ;;
    esac
    shift
done

if [[ "$alvo" == rtl ]]; then
    fontes=("$projeto/frontend/ula8bits.sv")
else
    tecnologia="$alvo"
    source technology/paths.sh
    netlist="$projeto/backend/synthesis/$alvo/deliverables/ula8bits_sintetizado.v"
    if [[ ! -s "$netlist" || ! -r "$CELL_MODELS" ]]; then
        echo "Simulação de portas requer a netlist $netlist e os modelos $CELL_MODELS." >&2
        exit 1
    fi
    fontes=("$(realpath -- "$CELL_MODELS")" "$netlist")
fi
command -v xrun >/dev/null || { echo "Xcelium indisponível no PATH." >&2; exit 1; }

export TOP_TB=ula8bits_tb
base="$projeto/backend/simulation/$alvo"
mkdir -p "$base"/{work,logs}
work="$(mktemp -d "$base/work/run.XXXXXXXX")"
log="$base/logs/${work##*/}.log"
cd "$work"

xrun -64bit -access +rwc -timescale 1ns/1ps -top "$TOP_TB" \
    -l "$log" -input "$projeto/simulation/$tcl" \
    "${opcoes[@]}" "${fontes[@]}" "$projeto/simulation/ula8bits_tb.sv"

if ! grep -Fq "SIMULACAO CONCLUIDA COM SUCESSO" "$log"; then
    echo "A simulação não confirmou aprovação. Verifique $log." >&2
    exit 1
fi
echo "Log: $log"
if [[ "$tcl" == waves.tcl ]]; then
    echo "Formas de onda: $work/waves.shm"
fi
if (( gui )); then
    command -v simvision >/dev/null || { echo "SimVision indisponível no PATH." >&2; exit 1; }
    simvision "$work/waves.shm" &
fi
