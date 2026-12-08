#!/system/bin/sh

# Alterna o estado global "Sensors off" usando o servico sensor_privacy.
# O estado e lido do proprio servico, sem arquivo de estado local.

STATE_SERVICE="sensor_privacy"

if ! service list | grep -q "$STATE_SERVICE"; then
    echo "sensor_privacy indisponivel neste sistema"
    exit 1
fi

VERSION=$(getprop ro.build.version.release | cut -d. -f1)

case "$VERSION" in
    10|11)
        SET_CODE=4
        STATE_CODE=3
        ;;
    12)
        SET_CODE=8
        STATE_CODE=6
        ;;
    13|14|15|16)
        SET_CODE=9
        STATE_CODE=6
        ;;
    *)
        echo "Android nao reconhecido: $VERSION"
        echo "Tentando os codigos do Android 13+"
        SET_CODE=9
        STATE_CODE=6
        ;;
esac

read_state() {
    local out
    out=$(service call "$STATE_SERVICE" "$STATE_CODE" 2>&1) || return 1
    case "$out" in
        *Parcel*)
            # Exemplo: Result: Parcel( 00000000 00000001   '........')
            # O valor booleano aparece como 00000001 quando os sensores estao desligados.
            case "$out" in
                *00000001*) return 0 ;;
                *) return 1 ;;
            esac
            ;;
        *)
            echo "Resposta inesperada ao consultar estado: $out" >&2
            return 1
            ;;
    esac
}

if read_state; then
    current=1
else
    current=0
fi

if [ "$current" -eq 1 ]; then
    new_state=0
    label="DESATIVADO"
else
    new_state=1
    label="ATIVADO"
fi

out=$(service call "$STATE_SERVICE" "$SET_CODE" i32 "$new_state" 2>&1)
rc=$?

if [ "$rc" -ne 0 ]; then
    echo "Falha ao chamar sensor_privacy: $out" >&2
    exit 1
fi

case "$out" in
    *Exception*|*Permission*|*denied*|*DENIED*)
        echo "Permissao negada ao chamar sensor_privacy: $out" >&2
        exit 1
        ;;
esac

echo "Sensors off $label (Android $VERSION, transacao $SET_CODE)"
