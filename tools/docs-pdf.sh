#!/usr/bin/env bash
# docs-pdf.sh · Genera los PDF de los entregables a partir de la documentación en Markdown.
# Se ejecuta en WSL: convierte con tools/md-a-html.py e imprime con Microsoft Edge de Windows.
#   tools/docs-pdf.sh            todos los entregables en out/entregables/
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
SALIDA="$RAIZ/out/entregables"
mkdir -p "$SALIDA"
EDGE="/mnt/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
[ -x "$EDGE" ] || { echo "No encuentro Microsoft Edge en $EDGE"; exit 1; }
win() { wslpath -w "$1"; }
base="file:///$(win "$RAIZ/docs" | tr '\\' '/')/"

pdf() {  # pdf <nombre> <título> <subtítulo> <base> <md...>
  local nombre="$1" titulo="$2" sub="$3" b="$4"; shift 4
  python3 "$RAIZ/tools/md-a-html.py" "$SALIDA/$nombre.html" "$titulo" "$sub" "$b" "$@"
  "$EDGE" --headless=new --disable-gpu --no-pdf-header-footer \
    --print-to-pdf="$(win "$SALIDA/$nombre.pdf")" "$(win "$SALIDA/$nombre.html")" >/dev/null 2>&1
  rm -f "$SALIDA/$nombre.html"
  echo "  $nombre.pdf ($(du -h "$SALIDA/$nombre.pdf" | cut -f1))"
}

cd "$RAIZ/docs"
echo ">> Entregables en $SALIDA"
pdf "01-Requisitos-y-diseno" "Requisitos y diseño" "Entregable 1 · distribución Linux para el robot UDITO" "$base" \
  01-requisitos-y-diseno.md adr/000*.md
pdf "07-Manual" "Manual de uso" "Entregable 7 · construir, instalar y usar Blaro-UDIT" "${base}manual/" \
  manual/README.md manual/construir.md manual/usb-ventoy.md manual/instalar.md manual/perfiles.md manual/repositorio-apt.md
pdf "08-Guion-de-la-demostracion" "Guion de la demostración" "Entregable 8 · qué enseñar, en qué orden y plan B" "$base" demostracion.md
if ls pruebas/informe*.md >/dev/null 2>&1; then
  pdf "06-Informe-de-pruebas" "Informe de pruebas" "Entregable 6 · Blaro-UDIT frente a Kali Linux" "${base}pruebas/" pruebas/informe*.md
fi
