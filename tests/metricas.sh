#!/bin/bash
# Mide las métricas del enunciado en el sistema donde se ejecuta (Blaro-UDIT o Kali)
# y las guarda en un CSV para el informe de pruebas.
#   RAM en reposo (free -m tras 2 min sin uso), disco (df -h /), arranque (systemd-analyze)
# Uso: tests/metricas.sh [etiqueta] [fichero.csv]
#   Ejemplo: tests/metricas.sh "blaro-udit-aula" metricas.csv
set -uo pipefail
ETIQUETA="${1:-$(. /etc/os-release; echo "$ID")}"
CSV="${2:-metricas.csv}"
ESPERA="${ESPERA:-120}"

. /etc/os-release
echo "Sistema: $PRETTY_NAME · etiqueta: $ETIQUETA"
SUBIDO=$(awk '{print int($1)}' /proc/uptime)
if [ "$SUBIDO" -lt "$ESPERA" ]; then
  echo "Esperando a que el sistema lleve $ESPERA s encendido (lleva $SUBIDO s)..."
  sleep $((ESPERA - SUBIDO))
fi

RAM=$(free -m | awk '/^Mem:/{print $3}')
DISCO=$(df -BM --output=used / | tail -1 | tr -dc 0-9)
# Total de "Startup finished in ... = 3min 28.494s" pasado a segundos
# (systemd usa "min" y "s", y "ms" si es muy corto)
ARRANQUE=$(systemd-analyze 2>/dev/null | head -1 | sed -n 's/.*= //p' | awk '{
  t = 0
  for (i = 1; i <= NF; i++) {
    v = $i
    if (v ~ /min$/) { sub(/min$/, "", v); t += v * 60 }
    else if (v ~ /ms$/) { sub(/ms$/, "", v); t += v / 1000 }
    else if (v ~ /s$/) { sub(/s$/, "", v); t += v }
  }
  printf "%.1f", t
}')
[ -z "$ARRANQUE" ] && ARRANQUE="NA"
NUCLEO=$(uname -r)
PAQUETES=$(dpkg-query -f '.\n' -W 2>/dev/null | wc -l)
OBJETIVO=$(systemctl get-default 2>/dev/null)
ROS="no"; [ -d /opt/ros ] && ROS="$(ls /opt/ros | tr '\n' ' ')"

printf '\n%-22s %s\n' "RAM en reposo:" "$RAM MB" "Disco usado (/):" "$DISCO MB" "Arranque:" "$ARRANQUE s" \
  "Núcleo:" "$NUCLEO" "Paquetes:" "$PAQUETES" "Arranque por defecto:" "$OBJETIVO" "ROS 2:" "$ROS"
systemd-analyze blame 2>/dev/null | head -8 | sed 's/^/    /'

[ -f "$CSV" ] || echo "fecha,etiqueta,sistema,ram_mb,disco_mb,arranque_s,nucleo,paquetes,objetivo,ros" > "$CSV"
echo "$(date -Is),$ETIQUETA,\"$PRETTY_NAME\",$RAM,$DISCO,$ARRANQUE,$NUCLEO,$PAQUETES,$OBJETIVO,\"$ROS\"" >> "$CSV"
echo "Guardado en $CSV"
