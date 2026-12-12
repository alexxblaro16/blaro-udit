# Logo de Blaro-UDIT, versión 2 (pulida).
#   Símbolo: engranaje amarillo de 8 dientes con una U recortada en negro; el hueco de la U es la
#   cara del robot (solo los ojos). Dos colores, sin capas de más: se lee también a 16-32 px.
#   UDIT: la U maciza con los brazos cortados en recto y el amarillo y negro de su web.
#   Blaro Studio: el borde del engranaje, en el color de la sombra dura de su rótulo.
#   Una sola familia tipográfica (URW Gothic) y lema corto, sin el nombre oficial de la universidad.
# Diseño propio: no reproduce ningún logotipo.
#   python hacer_logo_v2.py <URWGothic-Demi.otf> <URWGothic-Book.otf> <carpeta>
import math
import sys
from pathlib import Path
from hacer_logo import Fuente, simbolo_blaro_studio, svg

AMARILLO, NEGRO, BLANCO = "#eee865", "#181818", "#ffffff"
TEMAS = {
    # fondo, texto, texto secundario, borde del engranaje, color del guion de -udit
    "oscuro": (NEGRO, BLANCO, "#a9a9a9", "#7d7a2c", AMARILLO),
    "claro": (BLANCO, NEGRO, "#5a5a5a", NEGRO, NEGRO),
}
LEMA = "ROBOT OS  ·  ROBITA-LAB"


def engranaje(cx, cy, r_ext, r_int, dientes, ancho):
    """Contorno de engranaje con dientes trapezoidales (más anchos en la base)."""
    pts, paso = [], 2 * math.pi / dientes
    punta, base = ancho / 2 / r_ext, ancho / 2 / r_int * 1.3
    for i in range(dientes):
        a = i * paso + paso / 2   # un hueco arriba, no un diente: la U queda despejada
        for ang, r in ((a - base, r_int), (a - punta, r_ext), (a + punta, r_ext), (a + base, r_int)):
            pts.append(f"{cx + r * math.sin(ang):.2f},{cy - r * math.cos(ang):.2f}")
    return " ".join(pts)


def simbolo(tema="oscuro"):
    """Caja de 200x200."""
    sombra = TEMAS[tema][3]
    rueda = engranaje(96, 96, 90, 74, 8, 30)
    # Sin relieve: el color que era de la sombra pasa a ser el borde del engranaje
    return (f'<g><polygon points="{rueda}" fill="{AMARILLO}" stroke="{sombra}" stroke-width="7" stroke-linejoin="round"/>'
            # U maciza recortada: brazos cortados en recto arriba
            f'<path d="M60 48 V104 A36 36 0 0 0 132 104 V48 H112 V104 A16 16 0 0 1 80 104 V48 Z" fill="{NEGRO}"/>'
            # ojos del robot en el hueco de la U: óvalos con un brillo arriba, para que parezcan vivos
            f'<rect x="82.5" y="77" width="12" height="19" rx="6" fill="{NEGRO}"/>'
            f'<rect x="97.5" y="77" width="12" height="19" rx="6" fill="{NEGRO}"/>'
            f'<circle cx="91" cy="81.5" r="2.6" fill="{BLANCO}"/><circle cx="106" cy="81.5" r="2.6" fill="{BLANCO}"/></g>')


def nombre(demi, x, y, tam, tema):
    _, texto, _, _, guion = TEMAS[tema]
    a1 = demi.ancho("blaro", tam, -1)
    ag = demi.ancho("-", tam, -1)
    return (f'<path d="{demi.trazo("blaro", x, y, tam, -1)}" fill="{texto}"/>'
            f'<path d="{demi.trazo("-", x + a1, y, tam, -1)}" fill="{guion}"/>'
            f'<path d="{demi.trazo("UDIT", x + a1 + ag, y, tam, -1)}" fill="{AMARILLO if tema == "oscuro" else texto}"/>'
            ), a1 + ag + demi.ancho("UDIT", tam, -1)


def firma(demi, book, x, y, tema, tam=22):
    _, texto, sub, _, _ = TEMAS[tema]
    ah = book.ancho("hecho por", tam, 0.4)
    xs = x + ah + 12
    esc = tam / 70
    return (f'<path d="{book.trazo("hecho por", x, y, tam, 0.4)}" fill="{sub}"/>'
            f'<g transform="translate({xs:.1f},{y - tam * 1.12:.1f}) scale({esc:.3f})">{simbolo_blaro_studio()}</g>'
            f'<path d="{demi.trazo("Blaro Studio", xs + 100 * esc + 4, y, tam, 0.4)}" fill="{texto}"/>'
            ), xs + 100 * esc + 4 + demi.ancho("Blaro Studio", tam, 0.4) - x


def main():
    demi, book, salida = Fuente(sys.argv[1]), Fuente(sys.argv[2]), Path(sys.argv[3]) / "v2"
    salida.mkdir(parents=True, exist_ok=True)
    for tema, (fondo, texto, sub, _, _) in TEMAS.items():
        (salida / f"simbolo-{tema}.svg").write_text(svg(200, 200, simbolo(tema)), encoding="utf-8")

        # Horizontal: símbolo, nombre, lema
        x0 = 228
        nom, an = nombre(demi, x0, 112, 100, tema)
        lema = f'<path d="{book.trazo(LEMA, x0 + 4, 158, 26, 3)}" fill="{sub}"/>'
        ancho = int(x0 + max(an, book.ancho(LEMA, 26, 3)) + 24)
        base = f'<g transform="translate(6,6)">{simbolo(tema)}</g>{nom}{lema}'
        (salida / f"horizontal-{tema}.svg").write_text(svg(ancho, 212, base, fondo), encoding="utf-8")
        # Sin fondo, para ponerlo encima de otra imagen (Plymouth, GRUB, LightDM)
        (salida / f"horizontal-{tema}-sin-fondo.svg").write_text(svg(ancho, 212, base), encoding="utf-8")

        # Horizontal con la firma «hecho por Blaro Studio»
        fir, _ = firma(demi, book, x0 + 4, 202, tema)
        (salida / f"con-firma-{tema}.svg").write_text(
            svg(ancho, 224, base + fir, fondo, "Blaro-UDIT, hecho por Blaro Studio"),
            encoding="utf-8")

        # Vertical
        av = 560
        nom_v, anv = nombre(demi, 0, 0, 92, tema)
        lv = book.ancho(LEMA, 24, 3)
        fir_v, afv = firma(demi, book, 0, 0, tema)
        cuerpo_v = (f'<g transform="translate({av / 2 - 100},24)">{simbolo(tema)}</g>'
                    f'<g transform="translate({(av - anv) / 2:.1f},330)">{nom_v}</g>'
                    f'<path transform="translate({(av - lv) / 2:.1f},376)" d="{book.trazo(LEMA, 0, 0, 24, 3)}" fill="{sub}"/>'
                    f'<g transform="translate({(av - afv) / 2:.1f},436)">{fir_v}</g>')
        (salida / f"vertical-{tema}.svg").write_text(
            svg(av, 470, cuerpo_v, fondo, "Blaro-UDIT, hecho por Blaro Studio"), encoding="utf-8")
    print("hecho")


if __name__ == "__main__":
    main()
