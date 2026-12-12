# Logo de Blaro-UDIT con la U: un engranaje amarillo con una U gruesa dentro que hace de cabeza
# de robot, con sus dos ojos. Guiños sutiles a las dos marcas:
#   UDIT: fondo negro, amarillo de su web y la U maciza con los brazos cortados en recto.
#   Blaro Studio: la placa con la sombra dura desplazada de su rótulo.
# Diseño propio: no reproduce ningún logotipo.
#   python hacer_logo_u.py <URWGothic-Demi.otf> <URWGothic-Book.otf> <NimbusSans-Bold.otf> <carpeta>
import math
import sys
from pathlib import Path
from hacer_logo import Fuente, svg
from hacer_propuestas import Lienzo, AMARILLO, NEGRO, BLANCO

SOMBRA = "#3a3d42"   # gris de la sombra del rótulo de Blaro Studio


def engranaje(cx, cy, r_ext, r_int, dientes, ancho_diente):
    """Contorno de un engranaje: círculo de r_int con dientes rectos hasta r_ext."""
    pts = []
    paso = 2 * math.pi / dientes
    medio = ancho_diente / 2 / r_ext   # medio ángulo del diente en la punta
    base = medio * 1.35                 # algo más ancho en la base
    for i in range(dientes):
        a = i * paso
        for ang, r in ((a - base, r_int), (a - medio, r_ext), (a + medio, r_ext), (a + base, r_int)):
            pts.append(f"{cx + r * math.sin(ang):.2f},{cy - r * math.cos(ang):.2f}")
    return " ".join(pts)


def simbolo(fondo=NEGRO, ojos=BLANCO):
    """Caja de 200x200."""
    placa = (f'<rect x="20" y="20" width="176" height="176" rx="30" fill="{SOMBRA}"/>'
             f'<rect x="10" y="10" width="176" height="176" rx="30" fill="{NEGRO}" stroke="{SOMBRA}" stroke-width="3"/>')
    rueda = (f'<polygon points="{engranaje(98, 98, 76, 64, 12, 15)}" fill="{AMARILLO}"/>'
             f'<circle cx="98" cy="98" r="54" fill="{NEGRO}"/>')
    # U maciza: brazos cortados en recto arriba, curva abajo; su hueco es la cara del robot
    u = (f'<path d="M64 58 V104 A34 34 0 0 0 132 104 V58 H113 V104 A15 15 0 0 1 83 104 V58 Z" '
         f'fill="{AMARILLO}"/>')
    cara = (f'<circle cx="90.5" cy="90" r="6.5" fill="{ojos}"/><circle cx="105.5" cy="90" r="6.5" fill="{ojos}"/>'
            f'<rect x="91" y="104" width="14" height="3" rx="1.5" fill="{AMARILLO}" opacity=".85"/>')
    return f'<g>{placa}{rueda}{u}{cara}</g>'


def main():
    demi, book, negra = Fuente(sys.argv[1]), Fuente(sys.argv[2]), Fuente(sys.argv[3])
    salida = Path(sys.argv[4])
    (salida / "blaro-udit-u-simbolo.svg").write_text(svg(210, 210, simbolo()), encoding="utf-8")
    L = Lienzo(demi, book, negra)
    an, al, cuerpo = L.estandar(simbolo())
    (salida / "blaro-udit-u-con-firma-oscuro.svg").write_text(
        svg(an, al, cuerpo, NEGRO, "Blaro-UDIT, hecho por Blaro Studio"), encoding="utf-8")
    an, al, cuerpo = L.estandar(simbolo())
    # versión sin firma: solo nombre y lema
    x0 = 236
    nombre, fin1 = L.nombre_etiqueta(x0, BLANCO, AMARILLO)
    lema, fin2 = L.lema(x0, BLANCO, "#b9b9b9")
    an = int(max(fin1, fin2) + 30)
    (salida / "blaro-udit-u-horizontal-oscuro.svg").write_text(
        svg(an, 220, f'<g transform="translate(10,10)">{simbolo()}</g>{nombre}{lema}', NEGRO), encoding="utf-8")
    print("hecho")


if __name__ == "__main__":
    main()
