# Genera el logo de Blaro-UDIT en SVG (texto convertido a trazos, no depende de fuentes).
#   python hacer_logo.py <URWGothic-Demi.otf> <URWGothic-Book.otf> <carpeta de salida>
# URW Gothic viene con Ubuntu/Debian (paquete fonts-urw-base35, licencia AGPL con excepción de fuentes).
# Diseño propio de Blaro Studio: tuerca hexagonal (robot) con una B trazada como pista de circuito
# y un punto cian (LED / nodo de ROS).
import sys
from pathlib import Path
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen

AMBAR, MARINO, CIAN = "#f5b301", "#0f1724", "#22d3ee"
CLARO, GRIS = "#e6edf5", "#8aa0b8"
BS_AMARILLO, BS_GRIS = "#ffc400", "#3a3d42"


class Fuente:
    def __init__(self, ruta):
        self.f = TTFont(ruta)
        self.gs = self.f.getGlyphSet()
        self.cmap = self.f.getBestCmap()
        self.em = self.f["head"].unitsPerEm

    def ancho(self, texto, tam, espaciado=0.0):
        e = tam / self.em
        return sum(self.gs[self.cmap[ord(c)]].width * e + espaciado for c in texto) - espaciado

    def trazo(self, texto, x, y, tam, espaciado=0.0):
        """Devuelve el 'd' de un path con el texto, línea base en y."""
        e = tam / self.em
        pen = SVGPathPen(self.gs)
        for c in texto:
            g = self.gs[self.cmap[ord(c)]]
            g.draw(TransformPen(pen, (e, 0, 0, -e, x, y)))
            x += g.width * e + espaciado
        return pen.getCommands()


def simbolo(fondo_b=MARINO):
    """Símbolo en una caja de 200x200."""
    return f'''<g>
    <polygon points="100,6 181.4,53 181.4,147 100,194 18.6,147 18.6,53" fill="{AMBAR}"/>
    <polygon points="100,22 167.6,61 167.6,139 100,178 32.4,139 32.4,61" fill="none" stroke="{fondo_b}" stroke-opacity=".18" stroke-width="3"/>
    <g fill="none" stroke="{fondo_b}" stroke-width="17" stroke-linecap="round" stroke-linejoin="round">
      <path d="M78 54 V146"/>
      <path d="M78 54 H108 a21 21 0 0 1 0 42 H78"/>
      <path d="M78 96 H112 a25 25 0 0 1 0 50 H78"/>
      <path d="M78 96 H50"/>
    </g>
    <circle cx="47" cy="96" r="12" fill="{CIAN}" stroke="{fondo_b}" stroke-width="5"/>
  </g>'''


def simbolo_blaro_studio():
    """Símbolo de Blaro Studio (rótulo amarillo con la B), caja de 100x100."""
    return f'''<rect x="12" y="12" width="84" height="84" rx="10" fill="{BS_GRIS}"/><rect x="4" y="4" width="84" height="84" rx="10" fill="{BS_AMARILLO}"/><path d="M25.06 72V21.23H47.25Q52.8 21.23 57.13 22.33Q61.47 23.44 64.01 26.29Q66.56 29.14 66.56 34.46Q66.56 37.95 65 40.61Q63.44 43.27 60.55 45.02Q64.13 46.24 66.37 48.97Q68.61 51.71 68.61 56.34Q68.61 62.04 66.06 65.46Q63.52 68.88 58.88 70.44Q54.25 72 48.09 72ZM37.07 41.3H47.63Q50.67 41.3 52.38 39.89Q54.09 38.48 54.09 36.13Q54.09 33.7 52.38 32.37Q50.67 31.04 47.63 31.04H37.07ZM37.07 62.04H48.17Q52.04 62.04 53.98 60.49Q55.92 58.93 55.92 56.27Q55.92 53.61 53.98 52.09Q52.04 50.57 48.17 50.57H37.07Z" fill="{BS_GRIS}"/>'''


def svg(ancho, alto, cuerpo, fondo=None, titulo="Blaro-UDIT"):
    f = f'<rect width="{ancho}" height="{alto}" fill="{fondo}"/>' if fondo else ""
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{ancho}" height="{alto}" '
            f'viewBox="0 0 {ancho} {alto}" role="img" aria-label="{titulo}"><title>{titulo}</title>'
            f'<!-- Logo de Blaro-UDIT. Diseño de Blaro Studio. -->{f}{cuerpo}</svg>\n')


def main():
    demi, book, salida = Fuente(sys.argv[1]), Fuente(sys.argv[2]), Path(sys.argv[3])
    salida.mkdir(parents=True, exist_ok=True)

    # Símbolo solo (también sirve de icono)
    (salida / "blaro-udit-simbolo.svg").write_text(svg(200, 200, simbolo()), encoding="utf-8")

    for tema, texto, sub, fondo, marino in (("oscuro", CLARO, GRIS, MARINO, MARINO),
                                            ("claro", MARINO, "#51627a", "#ffffff", MARINO)):
        x0 = 236
        a1 = demi.ancho("blaro", 104, -1)
        nombre = (f'<path d="{demi.trazo("blaro", x0, 120, 104, -1)}" fill="{texto}"/>'
                  f'<path d="{demi.trazo("-udit", x0 + a1 + 2, 120, 104, -1)}" fill="{AMBAR}"/>')
        lema = f'<path d="{book.trazo("EL SISTEMA DEL ROBOT  ·  ROS 2 JAZZY", x0 + 4, 166, 25, 2.2)}" fill="{sub}"/>'
        ancho_total = int(max(x0 + a1 + 2 + demi.ancho("-udit", 104, -1),
                              x0 + 4 + book.ancho("EL SISTEMA DEL ROBOT  ·  ROS 2 JAZZY", 25, 2.2)) + 30)

        # Horizontal
        cuerpo = f'<g transform="translate(10,10)">{simbolo(marino)}</g>{nombre}{lema}'
        (salida / f"blaro-udit-horizontal-{tema}.svg").write_text(
            svg(ancho_total, 220, cuerpo, fondo), encoding="utf-8")

        # Horizontal con la firma «hecho por Blaro Studio»
        firma_y = 262
        hecho = book.trazo("hecho por", x0 + 4, firma_y, 24, 0.5)
        xs = x0 + 4 + book.ancho("hecho por", 24, 0.5) + 14
        bs = f'<g transform="translate({xs:.1f},{firma_y - 27}) scale(0.34)">{simbolo_blaro_studio()}</g>'
        nombre_bs = demi.trazo("Blaro Studio", xs + 40, firma_y, 24, 0.5)
        firma = (f'<line x1="{x0 + 4}" y1="204" x2="{ancho_total - 30}" y2="204" stroke="{sub}" stroke-opacity=".35" stroke-width="2"/>'
                 f'<path d="{hecho}" fill="{sub}"/>{bs}<path d="{nombre_bs}" fill="{texto}"/>')
        (salida / f"blaro-udit-con-firma-{tema}.svg").write_text(
            svg(ancho_total, 290, cuerpo + firma, fondo, "Blaro-UDIT, hecho por Blaro Studio"), encoding="utf-8")

        # Vertical (pantallas de inicio, portada de documentos)
        ancho_v = 640
        an = demi.ancho("blaro", 96, -1) + 2 + demi.ancho("-udit", 96, -1)
        xv = (ancho_v - an) / 2
        a1v = demi.ancho("blaro", 96, -1)
        nombre_v = (f'<path d="{demi.trazo("blaro", xv, 350, 96, -1)}" fill="{texto}"/>'
                    f'<path d="{demi.trazo("-udit", xv + a1v + 2, 350, 96, -1)}" fill="{AMBAR}"/>')
        lt = "EL SISTEMA DEL ROBOT  ·  ROS 2 JAZZY"
        al = book.ancho(lt, 22, 2)
        lema_v = f'<path d="{book.trazo(lt, (ancho_v - al) / 2, 394, 22, 2)}" fill="{sub}"/>'
        ahb = book.ancho("hecho por", 22, 0.5) + 14 + 36 + demi.ancho("Blaro Studio", 22, 0.5)
        xh = (ancho_v - ahb) / 2
        firma_v = (f'<path d="{book.trazo("hecho por", xh, 456, 22, 0.5)}" fill="{sub}"/>'
                   f'<g transform="translate({xh + book.ancho("hecho por", 22, 0.5) + 14:.1f},431) scale(0.31)">{simbolo_blaro_studio()}</g>'
                   f'<path d="{demi.trazo("Blaro Studio", xh + book.ancho("hecho por", 22, 0.5) + 14 + 36, 456, 22, 0.5)}" fill="{texto}"/>')
        cuerpo_v = f'<g transform="translate({ancho_v / 2 - 110},20) scale(1.1)">{simbolo(marino)}</g>{nombre_v}{lema_v}{firma_v}'
        (salida / f"blaro-udit-vertical-{tema}.svg").write_text(
            svg(ancho_v, 490, cuerpo_v, fondo, "Blaro-UDIT, hecho por Blaro Studio"), encoding="utf-8")
    print("hecho")


if __name__ == "__main__":
    main()
