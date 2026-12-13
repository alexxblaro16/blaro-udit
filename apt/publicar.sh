#!/bin/bash
# Genera el repositorio APT firmado de Blaro-UDIT a partir de los .deb.
# Uso: apt/publicar.sh <carpeta_con_debs> [salida]   (salida por defecto: apt/public)
#
# La clave de firma se busca, por este orden:
#   1. variable APT_GPG_PRIVATE_KEY (clave privada en ASCII; así la recibe la CI)
#   2. el anillo GnuPG de GNUPGHOME (por defecto .secrets/gnupg en el repositorio)
# El resultado se publica en GitHub Pages (rama gh-pages, carpeta apt/).
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
DEBS="${1:?Uso: apt/publicar.sh <carpeta_con_debs> [salida]}"
SALIDA="${2:-$RAIZ/apt/public}"
export GNUPGHOME="${GNUPGHOME:-$RAIZ/.secrets/gnupg}"
mkdir -p "$GNUPGHOME"; chmod 700 "$GNUPGHOME"

if [ -n "${APT_GPG_PRIVATE_KEY:-}" ]; then
  echo "$APT_GPG_PRIVATE_KEY" | gpg --batch --import 2>/dev/null
fi
CLAVE="$(gpg --list-secret-keys --with-colons 2>/dev/null | awk -F: '/^fpr/{print $10; exit}')"
[ -n "$CLAVE" ] || { echo "No hay clave de firma (ver docs/manual/repositorio-apt.md)"; exit 1; }

TRABAJO="$(mktemp -d)"; trap 'rm -rf "$TRABAJO"' EXIT
mkdir -p "$TRABAJO/conf"
sed "s/@CLAVE@/$CLAVE/" "$RAIZ/apt/conf/distributions" > "$TRABAJO/conf/distributions"
echo verbose > "$TRABAJO/conf/options"

# Si ya hay un repositorio publicado, se parte de él para conservar las versiones anteriores
if [ -d "$SALIDA/db" ]; then cp -r "$SALIDA/db" "$SALIDA/pool" "$TRABAJO/"; fi

for d in "$DEBS"/*.deb; do
  reprepro -b "$TRABAJO" --ignore=wrongdistribution includedeb noble "$d"
done
reprepro -b "$TRABAJO" export noble

rm -rf "$SALIDA"; mkdir -p "$SALIDA"
cp -r "$TRABAJO/dists" "$TRABAJO/pool" "$TRABAJO/db" "$SALIDA/"
gpg --armor --export "$CLAVE" > "$SALIDA/blaro-udit.asc"
gpg --export "$CLAVE" > "$SALIDA/blaro-udit.gpg"
cat > "$SALIDA/index.html" <<HTML
<!DOCTYPE html><meta charset="utf-8"><title>Repositorio APT de Blaro-UDIT</title>
<h1>Repositorio APT de Blaro-UDIT</h1>
<p>Los equipos con Blaro-UDIT ya lo tienen configurado. Para añadirlo a mano en Ubuntu 24.04:</p>
<pre>sudo curl -fsSL https://alexxblaro16.github.io/blaro-udit/apt/blaro-udit.gpg -o /usr/share/keyrings/blaro-udit.gpg
echo "deb [signed-by=/usr/share/keyrings/blaro-udit.gpg] https://alexxblaro16.github.io/blaro-udit/apt noble main" | sudo tee /etc/apt/sources.list.d/blaro-udit.list
sudo apt update && sudo apt install udit-robot</pre>
<p>Huella de la clave: <code>$CLAVE</code></p>
HTML
echo ">> Repositorio en $SALIDA (clave $CLAVE)"
reprepro -b "$TRABAJO" list noble
