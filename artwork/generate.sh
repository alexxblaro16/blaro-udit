#!/usr/bin/env bash
# Genera todas las imágenes de la identidad visual a partir de los SVG de artwork/src.
# Uso: artwork/generate.sh [directorio_salida]   (por defecto artwork/build)
# Necesita: rsvg-convert (librsvg2-bin), grub-mkfont (grub-common), fuentes DejaVu.
set -euo pipefail

AQUI="$(cd "$(dirname "$0")" && pwd)"
SRC="$AQUI/src"
OUT="${1:-$AQUI/build}"
mkdir -p "$OUT"

svg() { # svg <entrada.svg> <salida.png> <ancho> [alto]
  local alto=()
  [ -n "${4:-}" ] && alto=(-h "$4")
  # Se renderiza desde src/ para que funcionen las referencias relativas entre SVG
  (cd "$SRC" && rsvg-convert -w "$3" "${alto[@]}" "$1" -o "$OUT/$2")
}

# Logos sueltos (Plymouth los coloca en pantalla)
svg udit-provisional.svg logo-udit.png 336
svg robita-lab.svg logo-robita.png 512
svg blaro-udit.svg logo-blaro.png 576
svg blaro-udit.svg logo-blaro-peq.png 288

# Fondos a 1920x1080 y a 1024x768 (máquinas virtuales y monitores viejos)
svg fondo-arranque.svg grub-fondo.png 1920 1080
svg fondo-escritorio.svg escritorio.png 1920 1080
svg fondo-escritorio.svg escritorio-1024.png 1024 576

# Icono cuadrado (engranaje con la U, ver artwork/logo) para el menú, el instalador y el gestor de sesión
cp "$SRC/blaro-udit-simbolo.svg" "$OUT/icono.svg"
rsvg-convert -w 256 "$OUT/icono.svg" -o "$OUT/icono.png"
rsvg-convert -w 64 "$OUT/icono.svg" -o "$OUT/icono-64.png"

# Puntos de la animación de carga de Plymouth (giran alrededor de los logos)
for c in amarillo:eee865 tostado:7d7a2c; do
  nombre="${c%%:*}"; color="${c##*:}"
  echo "<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24'><circle cx='12' cy='12' r='10' fill='#$color'/></svg>" \
    | rsvg-convert -w 24 -o "$OUT/punto-$nombre.png"
done

# Piezas del menú de GRUB: barra de la opción elegida y caja de la terminal
# (estilo "pixmap" de 9 piezas; basta con el centro y los bordes laterales)
# GRUB no lee los PNG de paleta (lo que ImageMagick genera para un color liso): se fuerza
# color real (PNG24) o color real con transparencia (PNG32), si no la barra no se dibuja
for pieza in c n s e w ne nw se sw; do convert -size 8x8 xc:'#eee865' "PNG24:$OUT/sel_$pieza.png"; done
convert -size 8x8 xc:'#121212dd' "PNG32:$OUT/terminal_c.png"

# Fuentes de GRUB (formato pf2)
FUENTE="$(fc-match -f '%{file}' 'DejaVu Sans' 2>/dev/null || true)"
FUENTE_N="$(fc-match -f '%{file}' 'DejaVu Sans:bold' 2>/dev/null || true)"
grub-mkfont -s 22 -o "$OUT/dejavu-22.pf2" "$FUENTE"
grub-mkfont -s 28 -o "$OUT/dejavu-negrita-28.pf2" "$FUENTE_N"
grub-mkfont -s 16 -o "$OUT/dejavu-16.pf2" "$FUENTE"

echo "Imágenes generadas en $OUT:"
ls -1 "$OUT"
