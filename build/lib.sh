# Funciones comunes de los scripts de construcción. Se cargan con «. build/lib.sh».
# shellcheck shell=bash

RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../config/build.conf
. "$RAIZ/config/build.conf"

CHROOT="$WORK_DIR/chroot"
# shellcheck disable=SC2034  # la usan build-iso.sh y los ganchos
IMAGEN="$WORK_DIR/imagen"

paso() { printf '\n\033[1;33m==> %s\033[0m  (%s)\n' "$*" "$(date +%H:%M:%S)"; }
info() { printf '    %s\n' "$*"; }
error() { printf '\033[1;31mERROR:\033[0m %s\n' "$*" >&2; exit 1; }

requiere_root() { [ "$(id -u)" -eq 0 ] || error "hay que ejecutarlo como root (sudo)"; }

requiere() {
  local falta=()
  for c in "$@"; do command -v "$c" >/dev/null || falta+=("$c"); done
  [ ${#falta[@]} -eq 0 ] || error "faltan herramientas: ${falta[*]} (ver docs/manual/construir.md)"
}

montar_chroot() {
  mountpoint -q "$CHROOT/proc" || mount -t proc proc "$CHROOT/proc"
  mountpoint -q "$CHROOT/sys" || mount -t sysfs sysfs "$CHROOT/sys"
  mountpoint -q "$CHROOT/dev" || mount --bind /dev "$CHROOT/dev"
  mountpoint -q "$CHROOT/dev/pts" || mount --bind /dev/pts "$CHROOT/dev/pts"
  mountpoint -q "$CHROOT/run" || mount -t tmpfs tmpfs "$CHROOT/run"
}

desmontar_chroot() {
  for m in run dev/pts dev sys proc; do
    mountpoint -q "$CHROOT/$m" 2>/dev/null && umount -lf "$CHROOT/$m" || true
  done
}

# Ejecuta una orden dentro del chroot con el entorno de construcción
en_chroot() {
  chroot "$CHROOT" /usr/bin/env -i \
    HOME=/root PATH=/usr/sbin:/usr/bin:/sbin:/bin LANG=C.UTF-8 \
    DEBIAN_FRONTEND=noninteractive DEBCONF_NONINTERACTIVE_SEEN=true \
    BLARO_BUILD=1 VARIANT="$VARIANT" ROS_DISTRO="$ROS_DISTRO" \
    "$@"
}
