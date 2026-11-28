#!/usr/bin/env bash
set -euo pipefail

export PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

if (( $# < 1 || $# > 2 )) || [[ "${2:-}" != "" && "$2" != --gui ]]; then
    echo "Uso: $0 {45nm|180nm} [--gui]" >&2
    exit 2
fi
tecnologia="$1"
source technology/paths.sh

if [[ ! -r "$LIB_FILE" ]]; then
    echo "Liberty de $tecnologia ausente: $LIB_FILE" >&2
    exit 1
fi
command -v genus >/dev/null || { echo "Genus indisponível no PATH." >&2; exit 1; }

export LIB_FILE="$(realpath -- "$LIB_FILE")"
export OUTPUT_DIR="$PROJECT_DIR/backend/synthesis/$tecnologia"
export OPEN_GUI=0
[[ "${2:-}" != --gui ]] || OPEN_GUI=1

mkdir -p "$OUTPUT_DIR"/{work,reports,deliverables}
cd "$OUTPUT_DIR/work"
genus -log genus -overwrite -files "$PROJECT_DIR/sintese_${tecnologia}.tcl"

for rel in reports/ula8bits_area.rpt reports/ula8bits_power.rpt            deliverables/ula8bits_sintetizado.v; do
    if [[ ! -s "$OUTPUT_DIR/$rel" ]]; then
        echo "Arquivo de síntese ausente ou vazio: $OUTPUT_DIR/$rel" >&2
        exit 1
    fi
done
echo "Resultados: $OUTPUT_DIR"
