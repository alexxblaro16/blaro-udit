#!/bin/bash
# Prueba de /usr/lib/blaro-udit/sesiones-sin-esperar-red sobre una copia de la unidad real de
# systemd-user-sessions: la copia generada no lleva network.target, conserva el resto de
# dependencias y systemd la da por válida.  Uso: tests/sesiones-sin-red.sh
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
ORIG=/usr/lib/systemd/system/systemd-user-sessions.service
[ -f "$ORIG" ] || { echo "  [omitida] no hay $ORIG en este sistema"; exit 0; }
D="$(mktemp -d)"; trap 'rm -rf "$D"' EXIT
mkdir -p "$D/lib" "$D/etc"
cp "$ORIG" "$D/lib/"
sed -e "s#^ORIGEN=.*#ORIGEN=$D/lib/systemd-user-sessions.service#" \
    -e "s#^DESTINO=.*#DESTINO=$D/etc/systemd-user-sessions.service#" \
    -e 's#^if \[ -d /run/systemd/system \].*#true#' \
    "$RAIZ/packages/udit-base/usr/lib/blaro-udit/sesiones-sin-esperar-red" > "$D/script.sh"
sh "$D/script.sh"
F=0; ok() { echo "  [ok] $*"; }; mal() { echo "  [FALLO] $*"; F=$((F+1)); }
G="$D/etc/systemd-user-sessions.service"
grep -q '^After=.*network\.target' "$G" && mal "sigue esperando a network.target" || ok "sin network.target"
for dep in remote-fs.target nss-user-lookup.target home.mount; do
  grep -q "^After=.*$dep" "$G" && ok "conserva $dep" || mal "ha perdido $dep"
done
grep -q '^ExecStart=' "$G" && ok "conserva el resto de la unidad" || mal "unidad incompleta"
sh "$D/script.sh"; [ "$(grep -c '^After=' "$G")" = 1 ] && ok "generarlo dos veces da lo mismo" || mal "no es repetible"
exit $F
