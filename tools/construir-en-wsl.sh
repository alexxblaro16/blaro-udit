#!/bin/bash
# construir-en-wsl.sh · Lanza la construcción de una ISO en WSL desacoplada de la terminal.
#
# La construcción tarda 10-25 min. Si se lanza desde una terminal de Windows (o desde un
# asistente) y esa terminal se cierra, WSL mata el proceso a medias y deja el chroot montado.
# Con setsid se independiza: sigue aunque se cierre la ventana.
#
# Uso (desde Windows):
#   wsl -d Ubuntu -u root -- "/mnt/c/.../blaro-udit/tools/construir-en-wsl.sh" robot
#   wsl -d Ubuntu -- tail -f /var/tmp/blaro-build.log      # seguirla; acaba en «FIN rc=N»
# La ISO queda en /var/tmp/blaro-out/ (cópiala a out\ para probarla con VirtualBox).
# Variables opcionales: DESDE=N (reanudar en el paso N), OUT_DIR, WORK_DIR.
set -euo pipefail
VARIANTE="${1:-aula}"
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
REGISTRO="${REGISTRO:-/var/tmp/blaro-build.log}"
export OUT_DIR="${OUT_DIR:-/var/tmp/blaro-out}"
[ "$(id -u)" = 0 ] || { echo "Hay que ejecutarlo como root (wsl -u root)"; exit 1; }
if pgrep -f "build/build-iso.sh" >/dev/null; then echo "Ya hay una construcción en marcha"; exit 1; fi
: > "$REGISTRO"
setsid -f bash -c "cd '$RAIZ' && VARIANT='$VARIANTE' DESDE='${DESDE:-1}' build/build-iso.sh >> '$REGISTRO' 2>&1; echo \"FIN rc=\$?\" >> '$REGISTRO'"
echo "Construyendo la variante $VARIANTE; registro en $REGISTRO"
