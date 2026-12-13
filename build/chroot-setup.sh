#!/bin/bash
# Se ejecuta DENTRO del chroot. Convierte el Ubuntu mínimo de debootstrap en
# Blaro-UDIT: núcleo, arranque en vivo (casper), idioma español y los perfiles
# de la variante elegida (lista en /tmp/blaro/paquetes.list).
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

log() { printf '\033[36m  [chroot]\033[0m %s\n' "$*"; }
apt_inst() { apt-get install -y --no-install-recommends -o Dpkg::Options::=--force-confnew "$@"; }

# Ningún servicio arranca mientras se construye
printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d && chmod +x /usr/sbin/policy-rc.d

log "Repositorios de Ubuntu 24.04"
rm -f /etc/apt/sources.list
cat > /etc/apt/sources.list.d/ubuntu.sources <<EOF
Types: deb
URIs: ${BASE_MIRROR:-http://archive.ubuntu.com/ubuntu}
Suites: noble noble-updates noble-backports
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg

Types: deb
URIs: http://security.ubuntu.com/ubuntu
Suites: noble-security
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg
EOF

# Paquetes propios recién compilados, como repositorio local de confianza
cat > /etc/apt/sources.list.d/blaro-local.list <<EOF
deb [trusted=yes] file:/tmp/blaro/debs ./
EOF

# Respuestas previas a las preguntas de instalación
cat <<EOF | debconf-set-selections
wireshark-common wireshark-common/install-setuid boolean true
keyboard-configuration keyboard-configuration/layoutcode string es
keyboard-configuration keyboard-configuration/xkb-keymap select es
locales locales/default_environment_locale select es_ES.UTF-8
locales locales/locales_to_be_generated multiselect es_ES.UTF-8 UTF-8, en_US.UTF-8 UTF-8
tzdata tzdata/Areas select Europe
tzdata tzdata/Zones/Europe select Madrid
EOF

apt-get update
apt-get -y dist-upgrade

log "Sistema base, núcleo (HWE, para mini PC recientes) y arranque en vivo"
apt_inst systemd-sysv locales tzdata keyboard-configuration console-setup kbd \
  linux-image-generic-hwe-24.04 linux-firmware intel-microcode amd64-microcode \
  initramfs-tools casper plymouth plymouth-label \
  grub-common grub-pc-bin grub-efi-amd64-bin grub-efi-amd64-signed shim-signed efibootmgr \
  network-manager wpasupplicant iw wireless-regdb rfkill \
  sudo less nano vim-tiny bash-completion htop curl ca-certificates gnupg \
  dbus-user-session pciutils usbutils lshw dmidecode parted dosfstools e2fsprogs \
  laptop-detect os-prober

locale-gen es_ES.UTF-8 en_US.UTF-8 >/dev/null
update-locale LANG=es_ES.UTF-8 LANGUAGE=es_ES:es
ln -sf /usr/share/zoneinfo/Europe/Madrid /etc/localtime
echo Europe/Madrid > /etc/timezone
cat > /etc/default/keyboard <<EOF
XKBMODEL="pc105"
XKBLAYOUT="es"
XKBVARIANT=""
XKBOPTIONS=""
BACKSPACE="guess"
EOF
# Teclado y letra de la consola ya compilados (/etc/console-setup/cached_*). Sin esta caché,
# console-setup y keyboard-setup compilan el mapa de teclado con ckbcomp (perl) en cada arranque:
# 13,9 s y 7,1 s en la VM del perfil aula (docs/pruebas/v0.2.0/resultados.md)
# Ojo: setupcon usa la variable VARIANT como suya (buscaría /etc/default/keyboard.robot);
# aquí VARIANT es la de Blaro-UDIT, así que se le quita
env -u VARIANT setupcon --force --save-only

log "Paquetes de Blaro-UDIT: $(grep -v '^#' /tmp/blaro/paquetes.list | tr '\n' ' ')"
# Primero la base: trae los repositorios de ROS 2, VSCodium, Firefox y Metasploit
apt_inst udit-branding udit-base
rm -f /etc/apt/sources.list.d/metasploit.sources.disabled
# Durante la construcción, los paquetes udit-* salen del repositorio local
# (/tmp/blaro/debs). El repositorio publicado en GitHub Pages se aparta hasta
# el final: si todavía no está publicado, o va por detrás, rompería apt-get update.
mv /etc/apt/sources.list.d/blaro-udit.sources /tmp/blaro-udit.sources.apartado
apt-get update
# shellcheck disable=SC2046
apt_inst $(grep -v '^#' /tmp/blaro/paquetes.list | grep -v '^$')

# Paquetes que no deben estar (marca y peso)
apt-get purge -y --auto-remove snapd ubuntu-pro-client ubuntu-advantage-tools landscape-common motd-news-config \
  plymouth-theme-spinner plymouth-theme-ubuntu-text 2>/dev/null || true

log "Usuario en vivo y nombre del equipo"
cat > /etc/casper.conf <<EOF
# Sesión en vivo de Blaro-UDIT
export USERNAME="blaro"
export USERFULLNAME="Blaro-UDIT en vivo"
export HOST="blaro-udit"
export BUILD_SYSTEM="Ubuntu"
export FLAVOUR="Blaro-UDIT"
EOF
echo blaro-udit > /etc/hostname
printf '127.0.0.1\tlocalhost\n127.0.1.1\tblaro-udit\n::1\tlocalhost ip6-localhost ip6-loopback\n' > /etc/hosts

# Variante robot: arranca sin escritorio
if [ "${VARIANT:-aula}" = robot ]; then
  systemctl set-default multi-user.target
else
  systemctl set-default graphical.target
fi

log "Initramfs con Plymouth y casper"
update-initramfs -c -k all

log "Limpieza"
rm -f /etc/apt/sources.list.d/blaro-local.list /usr/sbin/policy-rc.d
mv /tmp/blaro-udit.sources.apartado /etc/apt/sources.list.d/blaro-udit.sources
apt-get clean
rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/* /root/.cache
truncate -s 0 /etc/machine-id
# Claves SSH del servidor: las genera openssh-server al instalarse en el chroot y serían las mismas
# en todos los equipos. Fuera: cada equipo crea las suyas al arrancar (blaro-claves-ssh.service)
rm -f /etc/ssh/ssh_host_*
rm -f /var/lib/dbus/machine-id
find /var/log -type f -exec truncate -s 0 {} +
# Logos de Ubuntu que ya estaban antes de udit-branding (base-files, Papirus);
# a partir de aquí no se reinstalan por /etc/dpkg/dpkg.cfg.d/blaro-sin-logos-ubuntu
rm -f /usr/share/pixmaps/ubuntu-logo* /usr/share/icons/*/*/apps/ubuntu-logo* /usr/share/plymouth/ubuntu-logo*

# Arranque más rápido: caché de bibliotecas al día y marcas de "actualizado".
# Sin esto, systemd ve /usr más nuevo que /etc/.updated y ejecuta ldconfig
# en cada arranque en vivo (1 min 7 s medido en la primera prueba).
ldconfig
touch /etc/.updated /var/.updated
