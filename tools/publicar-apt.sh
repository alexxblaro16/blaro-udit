#!/bin/bash
# publicar-apt.sh · Genera el repositorio APT firmado en una copia de la rama gh-pages, desde el PC.
#
# Es la alternativa a la CI mientras GitHub no tenga el secreto APT_GPG_PRIVATE_KEY: firma con la
# copia local de la clave (.secrets/blaro-udit-apt-PRIVADA.asc, que nunca se sube) en un anillo
# temporal que se borra al terminar. Conserva lo ya publicado (reprepro parte de su base de datos).
#
# Uso (en WSL, como usuario normal):
#   tools/publicar-apt.sh <carpeta de la rama gh-pages>
# Después, en esa carpeta: git add -A && git commit && git push origin gh-pages
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
PAGES="${1:?Uso: tools/publicar-apt.sh <carpeta de la rama gh-pages>}"
CLAVE_PRIVADA="${CLAVE_PRIVADA:-$RAIZ/.secrets/blaro-udit-apt-PRIVADA.asc}"
[ -f "$CLAVE_PRIVADA" ] || { echo "No encuentro la clave privada: $CLAVE_PRIVADA"; exit 1; }

DEBS="$(mktemp -d)"; export GNUPGHOME="$(mktemp -d)"
trap 'rm -rf "$DEBS" "$GNUPGHOME"' EXIT
chmod 700 "$GNUPGHOME"

echo ">> Paquetes $(cat "$RAIZ/VERSION")"
"$RAIZ/packages/build.sh" "$DEBS" >/dev/null
ls "$DEBS"

# La salida de reprepro se escribe primero en Linux (en /mnt/c no van los permisos ni los enlaces)
TRABAJO="$(mktemp -d)"; trap 'rm -rf "$DEBS" "$GNUPGHOME" "$TRABAJO"' EXIT
[ -d "$PAGES/apt/db" ] && cp -r "$PAGES/apt" "$TRABAJO/apt"
APT_GPG_PRIVATE_KEY="$(cat "$CLAVE_PRIVADA")" "$RAIZ/apt/publicar.sh" "$DEBS" "$TRABAJO/apt"

rm -rf "$PAGES/apt"; cp -r "$TRABAJO/apt" "$PAGES/apt"
touch "$PAGES/.nojekyll"   # sin Jekyll, GitHub Pages sirve tal cual las carpetas dists/ y pool/
echo ">> Repositorio listo en $PAGES/apt"
