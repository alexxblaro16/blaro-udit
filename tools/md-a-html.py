#!/usr/bin/env python3
"""md-a-html.py · Convierte documentos Markdown del proyecto en una página HTML lista para imprimir en PDF.

Uso: md-a-html.py <salida.html> <titulo> <subtitulo> <base_href> <doc1.md> [doc2.md ...]
  base_href: carpeta (file:///...) desde la que se resuelven las imágenes y enlaces relativos.
Varios .md se juntan en un solo documento, cada uno empezando en una página nueva.
"""
import datetime
import html
import pathlib
import re
import sys

import markdown

CSS = """
@page { size: A4; margin: 22mm 18mm 20mm 18mm; }
body { font-family: "Segoe UI", Arial, sans-serif; font-size: 10.5pt; line-height: 1.5; color: #1b2330; }
h1 { font-size: 20pt; color: #0f1724; border-bottom: 3px solid #f5b301; padding-bottom: 4px; margin-top: 0; }
h2 { font-size: 14pt; color: #0f1724; margin-top: 22px; border-left: 5px solid #22d3ee; padding-left: 8px; }
h3 { font-size: 11.5pt; color: #0f1724; margin-top: 16px; }
table { border-collapse: collapse; width: 100%; margin: 10px 0; font-size: 9.2pt; page-break-inside: auto; }
tr { page-break-inside: avoid; }
th { background: #0f1724; color: #fff; text-align: left; padding: 5px 7px; }
td { border-bottom: 1px solid #d7dde6; padding: 4px 7px; vertical-align: top; }
td:first-child { white-space: nowrap; }
tr:nth-child(even) td { background: #f4f6f9; }
code { font-family: Consolas, "Cascadia Mono", monospace; font-size: 8.8pt; background: #eef1f5; padding: 1px 4px; border-radius: 3px; }
pre { background: #0f1724; color: #e6edf3; padding: 10px 12px; border-radius: 6px; font-size: 8.5pt; white-space: pre-wrap; page-break-inside: avoid; }
pre code { background: none; color: inherit; padding: 0; }
blockquote { border-left: 4px solid #f5b301; margin: 10px 0; padding: 4px 12px; background: #fff8e6; }
img { max-width: 100%; border: 1px solid #d7dde6; border-radius: 4px; }
a { color: #0b7285; text-decoration: none; }
.doc { page-break-before: always; }
.portada { height: 245mm; display: flex; flex-direction: column; justify-content: center; text-align: center; page-break-after: always; }
.portada .bloque { background: #0f1724; border-radius: 14px; padding: 34px 20px 30px; margin: 0 10mm; }
.portada .logos { display: flex; justify-content: center; gap: 40px; align-items: center; margin-bottom: 28px; }
.portada .logos img { border: none; height: 60px; flex: none; }
.portada h1 { border: none; font-size: 28pt; margin: 10px 0; }
.portada .sub { font-size: 14pt; color: #4a5568; }
.portada .meta { margin-top: 60px; font-size: 10.5pt; color: #4a5568; line-height: 1.8; }
.franja { height: 6px; background: linear-gradient(90deg, #f5b301, #22d3ee); width: 60%; margin: 20px auto; border-radius: 3px; }
"""


def uri_windows(p: pathlib.Path) -> str:
    """En WSL, /mnt/c/... se pasa a file:///C:/... para que lo abra Edge (Windows)."""
    s = str(p.resolve())
    m = re.match(r"^/mnt/([a-z])/(.*)$", s)
    if m:
        return "file:///" + m.group(1).upper() + ":/" + m.group(2)
    return p.resolve().as_uri()


def main() -> None:
    if len(sys.argv) < 6:
        print(__doc__)
        sys.exit(1)
    salida, titulo, subtitulo, base = sys.argv[1:5]
    docs = [pathlib.Path(p) for p in sys.argv[5:]]
    raiz = pathlib.Path(__file__).resolve().parent.parent
    version = (raiz / "VERSION").read_text(encoding="utf-8").strip()

    partes = []
    for i, doc in enumerate(docs):
        texto = doc.read_text(encoding="utf-8")
        cuerpo = markdown.markdown(texto, extensions=["tables", "fenced_code", "toc", "sane_lists"])
        # Los enlaces a otros .md del repositorio no funcionan dentro del PDF: se dejan como texto
        cuerpo = re.sub(r'<a href="(?!https?:)[^"]*\.md[^"]*">(.*?)</a>', r"\1", cuerpo)
        partes.append(f'<section class="{"doc" if i else "doc primero"}">{cuerpo}</section>')

    fecha = datetime.date.today().strftime("%d/%m/%Y")
    logos = raiz / "artwork" / "build"
    portada = f"""
<div class="portada">
  <div class="bloque"><div class="logos">
    <img src="{uri_windows(logos / 'logo-udit.png')}" alt="UDIT" style="width:230px;height:auto;flex:none">
    <img src="{uri_windows(logos / 'logo-robita.png')}" alt="ROBITA-LAB">
  </div>
  <img src="{uri_windows(logos / 'logo-blaro.png')}" alt="Blaro-UDIT" style="height:90px;border:none;margin:0 auto"></div>
  <div class="franja"></div>
  <h1>{html.escape(titulo)}</h1>
  <div class="sub">{html.escape(subtitulo)}</div>
  <div class="meta">
    Blaro-UDIT {html.escape(version)} · UDIT · ROBITA-LAB<br>
    Alejandro Blanco Rodríguez<br>
    {fecha}
  </div>
</div>"""
    pagina = f"""<!DOCTYPE html>
<html lang="es"><head><meta charset="utf-8"><base href="{html.escape(base)}">
<title>{html.escape(titulo)}</title><style>{CSS}</style></head>
<body>{portada}{''.join(partes)}</body></html>"""
    # La primera sección no necesita salto de página (ya lo hace la portada)
    pagina = pagina.replace('class="doc primero"', 'class="primero"')
    pathlib.Path(salida).write_text(pagina, encoding="utf-8")


if __name__ == "__main__":
    main()
