# Caminhos relativos são interpretados a partir da raiz do projeto.
# Coloque os arquivos do laboratório nestas pastas ou sobrescreva as variáveis.
case "$tecnologia" in
    45nm)
        LIB_FILE="${LIB_45NM:-technology/45nm/cells.lib}"
        CELL_MODELS="${MODELOS_45NM:-technology/45nm/cells.v}"
        ;;
    180nm)
        LIB_FILE="${LIB_180NM:-technology/180nm/cells.lib}"
        CELL_MODELS="${MODELOS_180NM:-technology/180nm/cells.v}"
        ;;
    *)
        echo "Tecnologia inválida: $tecnologia. Use 45nm ou 180nm." >&2
        exit 2
        ;;
esac
