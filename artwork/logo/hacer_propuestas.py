# Propuestas de logo de Blaro-UDIT con rasgos de la identidad de UDIT (blanco y negro, amarillo
# de su web, formas macizas cortadas en recto, bloque de texto en mayúsculas a la derecha).
# Ninguna reproduce el logotipo de UDIT (marca registrada): son diseños propios de Blaro Studio.
#   python hacer_propuestas.py <URWGothic-Demi.otf> <URWGothic-Book.otf> <NimbusSans-Bold.otf> <carpeta>
import sys
from pathlib import Path
from hacer_logo import Fuente, simbolo_blaro_studio, svg

AMARILLO, NEGRO, BLANCO, GRIS = "#eee865", "#181818", "#ffffff", "#b9b9b9"
HEXA = "100,6 181.4,53 181.4,147 100,194 18.6,147 18.6,53"


def b_circuito(color, led, borde_led, grosor=17):
    """La B trazada como pista de circuito con su LED (la del primer logo)."""
    return f'''<g fill="none" stroke="{color}" stroke-width="{grosor}" stroke-linecap="round" stroke-linejoin="round">
      <path d="M78 54 V146"/><path d="M78 54 H108 a21 21 0 0 1 0 42 H78"/>
      <path d="M78 96 H112 a25 25 0 0 1 0 50 H78"/><path d="M78 96 H50"/></g>
    <circle cx="47" cy="96" r="12" fill="{led}" stroke="{borde_led}" stroke-width="5"/>'''


def tuerca_cortada(id_, relleno, b, led, borde_led):
    """A y B: la tuerca cortada en recto por arriba y por abajo, como las letras de UDIT
    cortadas por el borde de su logo."""
    return f'''<clipPath id="{id_}"><rect x="0" y="30" width="200" height="140"/></clipPath>
    <polygon clip-path="url(#{id_})" points="{HEXA}" fill="{relleno}"/>{b_circuito(b, led, borde_led)}'''


def b_maciza_con_pistas(id_):
    """C: B maciza (como las letras de UDIT) cuyos huecos son pistas de circuito con sus soldaduras."""
    return f'''<clipPath id="{id_}"><rect x="0" y="44" width="200" height="112"/></clipPath>
    <polygon points="{HEXA}" fill="{AMARILLO}"/>
    <g clip-path="url(#{id_})"><rect x="60" y="30" width="62" height="140" fill="{NEGRO}"/>
      <circle cx="118" cy="68" r="36" fill="{NEGRO}"/><circle cx="122" cy="130" r="38" fill="{NEGRO}"/></g>
    <path d="M80 68 H124 M80 130 H128" stroke="{AMARILLO}" stroke-width="5" stroke-linecap="round"/>
    <circle cx="80" cy="68" r="7" fill="{AMARILLO}"/><circle cx="80" cy="130" r="7" fill="{AMARILLO}"/>
    <circle cx="80" cy="68" r="2.5" fill="{NEGRO}"/><circle cx="80" cy="130" r="2.5" fill="{NEGRO}"/>
    <polygon points="166,86 146,99 166,112" fill="{AMARILLO}"/>
    <path d="M60 99 H48" stroke="{NEGRO}" stroke-width="14"/>
    <circle cx="42" cy="99" r="11" fill="{BLANCO}" stroke="{NEGRO}" stroke-width="5"/>'''


def bloque(id_):
    """D: bloque cuadrado macizo (como la marca de UDIT) con la B de circuito calada en negro."""
    return f'''<rect x="10" y="10" width="180" height="180" fill="{BLANCO}"/>{b_circuito(NEGRO, AMARILLO, NEGRO, 19)}'''


class Lienzo:
    def __init__(self, demi, book, negra):
        self.demi, self.book, self.negra = demi, book, negra

    def firma(self, x, y, ancho_raya, texto, sub, acento):
        b, d = self.book, self.demi
        xs = x + b.ancho("hecho por", 24, 0.5) + 14
        return (f'<rect x="{x}" y="{y - 64}" width="{ancho_raya}" height="4" fill="{acento}"/>'
                f'<path d="{b.trazo("hecho por", x, y, 24, 0.5)}" fill="{sub}"/>'
                f'<g transform="translate({xs:.1f},{y - 27}) scale(0.34)">{simbolo_blaro_studio()}</g>'
                f'<path d="{d.trazo("Blaro Studio", xs + 40, y, 24, 0.5)}" fill="{texto}"/>')

    def nombre_etiqueta(self, x0, texto, acento, minus=False):
        """«blaro-» + etiqueta amarilla «UDIT» (o «udit» en minúsculas)."""
        d, n = self.demi, self.negra
        a1, g = d.ancho("blaro", 104, -1), d.ancho("-", 104, -1)
        xe = x0 + a1 + g + 4
        if minus:
            au = d.ancho("udit", 104, -1)
            letras = f'<path d="{d.trazo("udit", xe + 12, 120, 104, -1)}" fill="{NEGRO}"/>'
            ae = au + 24
        else:
            au = n.ancho("UDIT", 88, 1)
            letras = f'<path d="{n.trazo("UDIT", xe + 14, 121, 88, 1)}" fill="{NEGRO}"/>'
            ae = au + 28
        return (f'<path d="{d.trazo("blaro", x0, 120, 104, -1)}" fill="{texto}"/>'
                f'<path d="{d.trazo("-", x0 + a1, 120, 104, -1)}" fill="{acento}"/>'
                f'<rect x="{xe:.1f}" y="42" width="{ae:.1f}" height="92" fill="{AMARILLO}"/>{letras}'), xe + ae

    def lema(self, x0, texto, sub):
        n = self.negra
        l1, l2 = "EL SISTEMA DEL ROBOT DE ROBITA-LAB", "UNIVERSIDAD DE DISEÑO, INNOVACIÓN Y TECNOLOGÍA"
        return (f'<path d="{n.trazo(l1, x0 + 4, 160, 19, 1.2)}" fill="{texto}"/>'
                f'<path d="{n.trazo(l2, x0 + 4, 184, 19, 1.2)}" fill="{sub}"/>'), x0 + 4 + n.ancho(l2, 19, 1.2)

    def estandar(self, simbolo, acento=AMARILLO, minus=False):
        x0 = 236
        nombre, fin1 = self.nombre_etiqueta(x0, BLANCO, acento, minus)
        lema, fin2 = self.lema(x0, BLANCO, GRIS)
        ancho = int(max(fin1, fin2) + 30)
        cuerpo = (f'<g transform="translate(10,10)">{simbolo}</g>{nombre}{lema}'
                  + self.firma(x0 + 4, 272, ancho - x0 - 34, BLANCO, GRIS, acento))
        return ancho, 300, cuerpo

    def en_bloque(self, simbolo):
        """D: como la composición del logo de UDIT: marca maciza a la izquierda y tres líneas de
        mayúsculas apretadas a la derecha, todo en blanco sobre negro."""
        n = self.negra
        x0, lineas = 236, ["BLARO-UDIT", "EL SISTEMA DEL ROBOT", "DE ROBITA-LAB"]
        partes, fin = [], 0
        for i, (t, tam) in enumerate(zip(lineas, (60, 40, 40))):
            y = (66, 124, 178)[i]
            col = AMARILLO if i == 0 else BLANCO
            partes.append(f'<path d="{n.trazo(t, x0, y, tam, 0.5)}" fill="{col}"/>')
            fin = max(fin, x0 + n.ancho(t, tam, 0.5))
        ancho = int(max(fin, 760) + 30)
        cuerpo = (f'<g transform="translate(10,10)">{simbolo}</g>' + "".join(partes)
                  + self.firma(x0 + 4, 272, ancho - x0 - 34, BLANCO, GRIS, AMARILLO))
        return ancho, 300, cuerpo


def main():
    demi, book, negra = Fuente(sys.argv[1]), Fuente(sys.argv[2]), Fuente(sys.argv[3])
    salida = Path(sys.argv[4]) / "propuestas"
    salida.mkdir(parents=True, exist_ok=True)
    L = Lienzo(demi, book, negra)
    propuestas = {
        "A-tuerca-cortada": L.estandar(tuerca_cortada("a", AMARILLO, NEGRO, BLANCO, NEGRO)),
        "B-blanco-y-negro": L.estandar(tuerca_cortada("b", BLANCO, NEGRO, AMARILLO, NEGRO), BLANCO),
        "C-maciza-con-pistas": L.estandar(b_maciza_con_pistas("c")),
        "D-bloque": L.en_bloque(bloque("d")),
    }
    for nombre, (an, al, cuerpo) in propuestas.items():
        (salida / f"{nombre}.svg").write_text(svg(an, al, cuerpo, NEGRO), encoding="utf-8")
    print("hecho")


if __name__ == "__main__":
    main()
