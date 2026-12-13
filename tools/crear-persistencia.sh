#!/bin/bash
# Crea el fichero de persistencia para Ventoy (ext4 con etiqueta casper-rw, la
# que busca casper en Ubuntu y en Blaro-UDIT).
# Uso: sudo tools/crear-persistencia.sh [tamaño_MB] [salida]
#   Después: copiar el fichero al USB de Ventoy (por ejemplo, a /persistence/) y
#   añadir a /ventoy/ventoy.json lo que imprime este script.
set -euo pipefail
TAM="${1:-4096}"
SALIDA="${2:-persistence-blaro-udit.dat}"
command -v mkfs.ext4 >/dev/null || { echo "Falta mkfs.ext4 (e2fsprogs)"; exit 1; }
echo ">> Creando $SALIDA de $TAM MB"
dd if=/dev/zero of="$SALIDA" bs=1M count=0 seek="$TAM" status=none   # fichero disperso: se crea al instante
mkfs.ext4 -q -F -L casper-rw -O ^has_journal "$SALIDA"
echo ">> Hecho. Copia «$SALIDA» al USB de Ventoy y pon esto en /ventoy/ventoy.json:"
cat <<JSON
{
  "persistence": [
    {
      "image": "/iso/$(ls ../out/*.iso 2>/dev/null | head -1 | xargs -r basename || echo blaro-udit-X.Y.Z-aula-amd64.iso)",
      "backend": "/persistence/$(basename "$SALIDA")",
      "autosel": 1
    }
  ]
}
JSON
echo "Al arrancar, elige «Probar Blaro-UDIT guardando los cambios»."
