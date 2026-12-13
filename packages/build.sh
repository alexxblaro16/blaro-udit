#!/usr/bin/env bash
# Construye todos los paquetes .deb de Blaro-UDIT.
#
# Cada carpeta de packages/ con un DEBIAN/control es un paquete. Los metapaquetes
# (udit-robot, udit-redes...) solo tienen DEBIAN/control: añadir una herramienta
# a un perfil es añadirla a la línea Depends y volver a construir.
#
# Uso: packages/build.sh [directorio_salida]     (por defecto out/debs)
# Necesita: dpkg-deb, rsvg-convert, grub-mkfont, convert (ImageMagick)
set -euo pipefail

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=../config/build.conf
. "$RAIZ/config/build.conf"
SALIDA="${1:-$OUT_DIR/debs}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$SALIDA"

echo ">> Generando las imágenes de la identidad visual"
"$RAIZ/artwork/generate.sh" "$TMP/arte" >/dev/null

construir() {
  local dir="$1" nombre
  nombre="$(basename "$dir")"
  local copia="$TMP/$nombre"
  rm -rf "$copia"
  # Se copia a un sistema de archivos Linux: en /mnt/c los permisos no valen
  cp -r "$dir" "$copia"
  rm -f "$copia/README.md"

  # Ganchos de cada paquete (por ejemplo, meter las imágenes o descargar binarios)
  if [ -f "$copia/.preparar" ]; then
    ARTE="$TMP/arte" RAIZ="$RAIZ" bash "$copia/.preparar" "$copia"
    rm -f "$copia/.preparar"
  fi

  # Versión y nombre en clave en todos los ficheros de texto
  grep -rlI '@VERSION@\|@CODENAME@' "$copia" 2>/dev/null | while read -r f; do
    sed -i "s/@VERSION@/$DISTRO_VERSION/g; s/@CODENAME@/$DISTRO_CODENAME/g" "$f"
  done

  # Permisos correctos: scripts del paquete y binarios ejecutables, resto 644
  find "$copia" -type d -exec chmod 755 {} +
  find "$copia" -type f -exec chmod 644 {} +
  for s in preinst postinst prerm postrm config; do
    [ -f "$copia/DEBIAN/$s" ] && chmod 755 "$copia/DEBIAN/$s"
  done
  # Todo fichero que empieza por "#!" es un script ejecutable; y los binarios ELF también
  find "$copia" -path "$copia/DEBIAN" -prune -o -type f -print | while read -r f; do
    if head -c2 "$f" | grep -q '#!' || head -c4 "$f" | grep -q 'ELF'; then chmod 755 "$f"; fi
  done
  # Las librerías .so tienen que poder leerse
  find "$copia" -name '*.so*' -type f -exec chmod 755 {} +
  # netplan exige que su configuración solo la lea root (si no, avisa en cada arranque)
  [ -d "$copia/etc/netplan" ] && find "$copia/etc/netplan" -type f -exec chmod 600 {} +

  # Tamaño instalado (lo pide la política de Debian)
  local kb
  kb="$(du -sk --exclude=DEBIAN "$copia" | cut -f1)"
  grep -q '^Installed-Size:' "$copia/DEBIAN/control" || echo "Installed-Size: $kb" >> "$copia/DEBIAN/control"

  # dpkg-deb pone el nombre estándar paquete_versión_arquitectura.deb
  dpkg-deb --root-owner-group -Zxz --build "$copia" "$SALIDA/" >/dev/null
  echo "   $nombre $DISTRO_VERSION"
}

echo ">> Construyendo paquetes en $SALIDA"
for dir in "$RAIZ"/packages/*/; do
  [ -f "$dir/DEBIAN/control" ] || continue
  if [ -n "${SOLO:-}" ] && [ "$(basename "$dir")" != "$SOLO" ]; then continue; fi
  construir "$dir"
done
