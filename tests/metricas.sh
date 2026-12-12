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
ARRANQUE=$(systemd-analyze 2>/dev/null | grep -oP '= \K[0-9.]+(?=s)' | head -1)
[ -z "$ARRANQUE" ] && ARRANQUE=$(systemd-analyze 2>/dev/null | grep -oP '= \K.*' | head -1)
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
