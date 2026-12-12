#!/bin/bash
# Busca marca visible de Ubuntu en un sistema Blaro-UDIT arrancado (criterio RF-10).
# No cuenta los nombres técnicos (paquetes, rutas de repositorios, UBUNTU_CODENAME).
set -uo pipefail
F=0
mira() { if eval "$2" >/dev/null 2>&1; then printf '  [FALLO] %s\n' "$1"; F=$((F+1)); else printf '  [ok] %s\n' "$1"; fi; }
mira "os-release no dice Ubuntu en NAME/PRETTY_NAME" "grep -Ei '^(NAME|PRETTY_NAME)=.*ubuntu' /etc/os-release"
mira "lsb_release no dice Ubuntu" "lsb_release -d 2>/dev/null | grep -i ubuntu"
mira "/etc/issue no dice Ubuntu" "grep -i ubuntu /etc/issue"
mira "el tema de Plymouth no es de Ubuntu" "plymouth-set-default-theme 2>/dev/null | grep -Ei 'ubuntu|spinner|bgrt'"
mira "no hay logos de Ubuntu instalados" "find /usr/share/plymouth /usr/share/pixmaps /usr/share/backgrounds /usr/share/icons -iname '*ubuntu*logo*' | grep ."
mira "el menú de GRUB no dice Ubuntu" "[ -f /boot/grub/grub.cfg ] && grep -i \"menuentry 'Ubuntu\" /boot/grub/grub.cfg"
mira "la bienvenida (motd) no dice Ubuntu" "run-parts /etc/update-motd.d 2>/dev/null | grep -i ubuntu"
mira "el aviso legal de la consola no dice Ubuntu" "grep -i ubuntu /etc/legal"
mira "no hay snapd" "dpkg -s snapd"
echo; [ $F -eq 0 ] && echo "Sin marca de Ubuntu." || echo "$F fallos."
exit $F
