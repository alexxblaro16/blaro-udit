#!/bin/bash
# Pruebas estáticas del repositorio (no necesitan root ni construir la ISO).
# Las ejecuta la integración continua en cada cambio.
set -uo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
cd "$RAIZ" || exit 1
F=0
ok()  { printf '  [ok] %s\n' "$*"; }
mal() { printf '  [FALLO] %s\n' "$*"; F=$((F+1)); }

echo "== Versión"
grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$' VERSION && ok "VERSION es semántica ($(cat VERSION))" || mal "VERSION no es MAYOR.MENOR.PARCHE"

echo "== Paquetes"
for c in packages/*/DEBIAN/control; do
  p="$(basename "$(dirname "$(dirname "$c")")")"
  grep -q "^Package: $p$" "$c" && ok "$p: el nombre coincide con la carpeta" || mal "$p: Package distinto de la carpeta"
  for campo in Version Architecture Maintainer Description; do
    grep -q "^$campo:" "$c" || mal "$p: falta el campo $campo"
  done
done
for perfil in udit-robot udit-redes udit-seguridad udit-aula udit-branding; do
  [ -f "packages/$perfil/DEBIAN/control" ] && ok "existe el perfil obligatorio $perfil" || mal "falta el perfil $perfil"
done

echo "== Herramientas obligatorias del enunciado en los perfiles"
exige() { # exige <perfil> <paquete>...
  local perfil="$1"; shift
  for d in "$@"; do
    grep -Pzo '(?s)Depends:.*?\n(?=[A-Z])' "packages/$perfil/DEBIAN/control" | tr '\0' '\n' | grep -qw -- "$d" \
      && ok "$perfil incluye $d" || mal "$perfil NO incluye $d"
  done
}
exige udit-robot ros-jazzy-ros-base python3-colcon-common-extensions python3-rosdep python3-serial udit-arduino-cli pipewire espeak-ng python3-opencv udit-llama-cpp openssh-server git
exige udit-redes wireshark nmap tcpdump iperf3 mtr-tiny traceroute bind9-dnsutils
exige udit-seguridad ufw nftables suricata lynis fail2ban gvm openssh-server metasploit-framework john hydra aircrack-ng sleuthkit autopsy python3-pandas
exige udit-aula xfce4-session lightdm firefox codium
[ -x packages/udit-seguridad/usr/bin/burpsuite ] || [ -f packages/udit-seguridad/usr/bin/burpsuite ] && ok "lanzador de Burp Suite" || mal "falta el lanzador de Burp Suite"
[ -f packages/udit-seguridad/usr/bin/zaproxy ] && ok "lanzador de OWASP ZAP" || mal "falta el lanzador de ZAP"

echo "== Scripts de shell"
if command -v shellcheck >/dev/null; then
  for s in build/*.sh packages/build.sh artwork/generate.sh tests/*.sh tools/*.sh apt/*.sh; do
    [ -f "$s" ] || continue
    shellcheck -S error "$s" >/dev/null 2>&1 && ok "shellcheck $s" || mal "shellcheck $s"
  done
else
  for s in build/*.sh packages/build.sh artwork/generate.sh tests/*.sh tools/*.sh apt/*.sh; do
    [ -f "$s" ] || continue
    bash -n "$s" && ok "sintaxis $s" || mal "sintaxis $s"
  done
fi

echo "== Marca de Ubuntu"
# Las líneas que BORRAN los logos (rm en la receta) o impiden que dpkg los instale
# (path-exclude) son justo lo contrario de usarlos: no cuentan
if grep -rIn --exclude-dir=.git -E 'ubuntu-logo|ubuntu_logo|Ubuntu®' packages artwork build 2>/dev/null \
   | grep -v -E ':[0-9]+:(path-exclude=|rm -f )' | grep -q .; then
  mal "hay referencias a logos de Ubuntu en packages/, artwork/ o build/"
else
  ok "sin logos de Ubuntu en los fuentes"
fi
grep -q '^NAME="Blaro-UDIT"' packages/udit-branding/usr/lib/os-release && ok "os-release con nombre propio" || mal "os-release sin nombre propio"

echo "== Seguridad de la imagen"
grep -q 'rm -f /etc/ssh/ssh_host_' build/chroot-setup.sh && ok "la ISO no lleva claves SSH de servidor (cada equipo crea las suyas)" \
  || mal "build/chroot-setup.sh no borra las claves SSH del servidor: todos los equipos tendrían las mismas"
[ -f packages/udit-base/usr/lib/systemd/system/blaro-claves-ssh.service ] && ok "servicio que crea las claves SSH en el primer arranque" \
  || mal "falta blaro-claves-ssh.service"

echo "== Inicio de sesión sin esperar a la red"
if bash tests/sesiones-sin-red.sh > /tmp/blaro-sesiones.txt 2>&1; then ok "sesiones-sin-esperar-red quita network.target y conserva lo demás"
else cat /tmp/blaro-sesiones.txt; mal "sesiones-sin-esperar-red no hace lo que debe"; fi

echo "== Documentación obligatoria"
for d in README.md CHANGELOG.md CONTRIBUTING.md LICENSE docs/01-requisitos-y-diseno.md; do
  [ -s "$d" ] && ok "$d" || mal "falta $d"
done

echo
[ $F -eq 0 ] && echo "Todas las pruebas estáticas pasan." || echo "$F fallos."
exit $F
