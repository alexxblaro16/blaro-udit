#!/bin/bash
# probar-ventoy.sh · Monta un "pincho" Ventoy virtual con la ISO de Blaro-UDIT y su
# fichero de persistencia, para probar el requisito del USB sin tocar un pincho real.
#
# Hace en un fichero de disco lo mismo que el manual (docs/manual/usb-ventoy.md) hace en el
# pincho: instala Ventoy (GPT, con Secure Boot), copia la ISO a /iso, crea el fichero de
# persistencia (ext4 con etiqueta casper-rw) en /persistence y escribe /ventoy/ventoy.json.
# Después tools/probar-ventoy.ps1 convierte el fichero en un disco de VirtualBox y lo arranca.
#
# Uso (WSL o Linux, como root):
#   sudo tools/probar-ventoy.sh <iso> <salida.img> [tamaño_GB=8] [persistencia_MB=2048] [ventoy_dir]
# ventoy_dir: carpeta de ventoy-X.Y.Z-linux (por defecto, se descarga la 1.1.18 y se comprueba su SHA256)
set -euo pipefail
ISO="$(readlink -f "$1")"; IMG="$2"; GB="${3:-8}"; PERS_MB="${4:-2048}"
VENTOY="${5:-/var/tmp/blaro-descargas/ventoy-1.1.18}"
VENTOY_SHA256="d86ff9de63d94c8b8f1f6b14d23c55af4b88e8207bf2893890892a6a97b1ad54"
AQUI="$(cd "$(dirname "$0")" && pwd)"
[ "$(id -u)" = 0 ] || { echo "Hay que ejecutarlo como root (sudo)"; exit 1; }
[ -f "$ISO" ] || { echo "No existe la ISO $ISO"; exit 1; }

# 1. Ventoy para Linux (oficial, con su SHA256 publicado)
if [ ! -x "$VENTOY/Ventoy2Disk.sh" ]; then
  d="$(dirname "$VENTOY")"; mkdir -p "$d"; cd "$d"
  curl -sSLO https://github.com/ventoy/Ventoy/releases/download/v1.1.18/ventoy-1.1.18-linux.tar.gz
  echo "$VENTOY_SHA256  ventoy-1.1.18-linux.tar.gz" | sha256sum -c
  tar xzf ventoy-1.1.18-linux.tar.gz; cd - >/dev/null
fi
# El núcleo de WSL no trae exFAT: se monta con FUSE
# Ventoy2Disk necesita parted para crear las particiones
export DEBIAN_FRONTEND=noninteractive
for p in mount.exfat-fuse:exfat-fuse parted:parted; do
  command -v "${p%%:*}" >/dev/null || apt-get install -y -q "${p#*:}" >/dev/null
done

# 2. Disco vacío y dispositivo de bucle con particiones
echo ">> Disco de $GB GB en $IMG"
rm -f "$IMG"; truncate -s "${GB}G" "$IMG"
LOOP="$(losetup -f --show -P "$IMG")"
MNT="$(mktemp -d)"
limpiar() { mountpoint -q "$MNT" && umount "$MNT"; losetup -d "$LOOP" 2>/dev/null || true; rmdir "$MNT" 2>/dev/null || true; }
trap limpiar EXIT

# 3. Ventoy (GPT para UEFI, con Secure Boot). Pregunta dos veces si se borra el disco: "y"
echo ">> Instalando Ventoy en $LOOP"
( cd "$VENTOY" && printf 'y\ny\n' | ./Ventoy2Disk.sh -I -g "$LOOP" ) | tail -5
partprobe "$LOOP" 2>/dev/null || true; sleep 2

# 4. ISO, persistencia y ventoy.json en la partición de datos (exFAT)
mount.exfat-fuse "${LOOP}p1" "$MNT"
mkdir -p "$MNT/iso" "$MNT/persistence" "$MNT/ventoy"
echo ">> Copiando $(basename "$ISO")"
cp "$ISO" "$MNT/iso/"
"$AQUI/crear-persistencia.sh" "$PERS_MB" "$MNT/persistence/persistence-blaro-udit.dat" >/dev/null
cat > "$MNT/ventoy/ventoy.json" <<JSON
{
  "persistence": [
    {
      "image": "/iso/$(basename "$ISO")",
      "backend": "/persistence/persistence-blaro-udit.dat",
      "autosel": 1
    }
  ]
}
JSON
sync; ls -laR "$MNT" | grep -v '^total'
echo ">> Hecho: $IMG (conviértelo con VBoxManage convertfromraw o usa tools/probar-ventoy.ps1)"
