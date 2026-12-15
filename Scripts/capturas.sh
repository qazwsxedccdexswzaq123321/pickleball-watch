#!/bin/bash
# Abre la app en el simulador y fotografía cada pantalla.
# Uso: Scripts/capturas.sh ruta/a/Reloj.app carpeta_de_salida
set -euo pipefail
APP="$1"; SALIDA="$2"
ID=$(/usr/libexec/PlistBuddy -c "Print CFBundleIdentifier" "$APP/Info.plist")
mkdir -p "$SALIDA"

# Imprime el identificador del primer reloj disponible cuyo nombre encaje.
buscar() {
  xcrun simctl list devices available -j | python3 -c '
import json, re, sys
for runtime, relojes in sorted(json.load(sys.stdin)["devices"].items(), reverse=True):
    if "watchOS" in runtime:
        for r in relojes:
            if re.search(sys.argv[1], r["name"]):
                print(r["udid"]); sys.exit()
' "$1"
}

partido() { # juegos, jugadas (n = nosotros, e = ellos)
  python3 -c '
import json, sys
print(json.dumps({
  "configuracion": {"modalidad": "dobles", "sistema": "cambioDeSaque", "puntosParaGanar": 11,
                    "juegos": int(sys.argv[1]), "primerSaque": "nosotros"},
  "jugadas": [{"n": "nosotros", "e": "ellos"}[j] for j in sys.argv[2]]}))' "$1" "$2"
}

capturar() { # nombre, juegos, jugadas
  xcrun simctl terminate "$RELOJ" "$ID" 2>/dev/null || true
  local docs; docs="$(xcrun simctl get_app_container "$RELOJ" "$ID" data)/Documents"
  mkdir -p "$docs"; rm -f "$docs/partidoEnCurso.json"
  if [ -n "${3:-}" ]; then partido "$2" "$3" > "$docs/partidoEnCurso.json"; fi
  SIMCTL_CHILD_SIN_SALUD=1 xcrun simctl launch "$RELOJ" "$ID"
  sleep 12
  xcrun simctl io "$RELOJ" screenshot "$SALIDA/$TAMANO-$1.png"
}

for par in "pequeno:4[012]mm" "grande:Ultra|49mm|46mm"; do
  TAMANO="${par%%:*}"; RELOJ=$(buscar "${par#*:}")
  if [ -z "$RELOJ" ]; then echo "No hay simulador $TAMANO"; continue; fi
  xcrun simctl bootstatus "$RELOJ" -b
  xcrun simctl install "$RELOJ" "$APP"
  capturar 1-inicio 1
  capturar 2-marcador 1 nnnnnnneeeeenne
  capturar 3-cambio-de-lado 1 nnnnnn
  capturar 4-tres-juegos 3 nnnnnnnnnnneeeeeeeeeeenn
  capturar 5-final 1 nnnnnnnnnnn
  xcrun simctl shutdown "$RELOJ"
done
ls -l "$SALIDA"
