# Versión «UDIT» del logo de Blaro-UDIT: mismo símbolo y misma firma, con los rasgos de la
# identidad de la universidad (blanco y negro, amarillo de su web, mayúsculas de palo muy
# gruesas). No reproduce el logo de UDIT, que es marca registrada: solo se inspira en él.
#   python hacer_logo_udit.py <URWGothic-Demi.otf> <URWGothic-Book.otf> <NimbusSans-Bold.otf> <carpeta>
import sys
from pathlib import Path
from hacer_logo import Fuente, simbolo_blaro_studio, svg

AMARILLO, NEGRO, BLANCO = "#eee865", "#181818", "#ffffff"


def simbolo(fondo, n=""):
    """Tuerca amarilla con una B maciza a la manera de las letras de UDIT (muy gruesa, huecos en
    rendija y cortada por los bordes de la tuerca) y el LED de circuito; caja de 200x200.
    Sobre fondo blanco la tuerca lleva un borde negro (el amarillo solo se pierde)."""
    hexa = "100,6 181.4,53 181.4,147 100,194 18.6,147 18.6,53"
    borde = (f'<polygon points="{hexa}" fill="none" stroke="{NEGRO}" stroke-width="6" stroke-linejoin="round"/>'
             if fondo == BLANCO else "")
    corte = f"tuerca{n}"
    return f'''<g>
    <clipPath id="{corte}"><rect x="0" y="44" width="200" height="112"/></clipPath>
    <polygon points="{hexa}" fill="{AMARILLO}"/>
    <g clip-path="url(#{corte})">
      <rect x="60" y="30" width="62" height="140" fill="{NEGRO}"/>
      <circle cx="118" cy="68" r="36" fill="{NEGRO}"/>
      <circle cx="122" cy="130" r="38" fill="{NEGRO}"/>
    </g>
    <rect x="82" y="63" width="42" height="9" rx="4.5" fill="{AMARILLO}"/>
    <rect x="82" y="126" width="46" height="9" rx="4.5" fill="{AMARILLO}"/>
    <polygon points="166,86 146,99 166,112" fill="{AMARILLO}"/>
    <path d="M60 99 H48" stroke="{NEGRO}" stroke-width="14"/>
    <circle cx="42" cy="99" r="11" fill="{BLANCO}" stroke="{NEGRO}" stroke-width="5"/>
    {borde}
  </g>'''


def main():
    demi, book, negra = Fuente(sys.argv[1]), Fuente(sys.argv[2]), Fuente(sys.argv[3])
    salida = Path(sys.argv[4])
    (salida / "blaro-udit-udit-simbolo.svg").write_text(svg(200, 200, simbolo(NEGRO, "s")), encoding="utf-8")

    lema1 = "EL SISTEMA DEL ROBOT DE ROBITA-LAB"
    lema2 = "UNIVERSIDAD DE DISEÑO, INNOVACIÓN Y TECNOLOGÍA"
    # acento: guion y raya de la firma (amarillo sobre negro, negro sobre blanco)
    for tema, texto, sub, fondo, acento in (("oscuro", BLANCO, "#b9b9b9", NEGRO, AMARILLO),
                                            ("claro", NEGRO, "#4c4c4c", BLANCO, NEGRO)):
        x0, base, tam = 236, 120, 104
        a1 = demi.ancho("blaro", tam, -1)
        guion = demi.ancho("-", tam, -1)
        # Etiqueta amarilla con UDIT en mayúsculas de palo gruesas (fuente genérica)
        tu = 88
        au = negra.ancho("UDIT", tu, 1)
        xe = x0 + a1 + guion + 4
        ae = au + 28
        etiqueta = (f'<rect x="{xe:.1f}" y="{base - 78}" width="{ae:.1f}" height="92" fill="{AMARILLO}"'
                    + (f' stroke="{NEGRO}" stroke-width="4"' if fondo == BLANCO else "") + '/>'
                    f'<path d="{negra.trazo("UDIT", xe + 14, base + 1, tu, 1)}" fill="{NEGRO}"/>')
        nombre = (f'<path d="{demi.trazo("blaro", x0, base, tam, -1)}" fill="{texto}"/>'
                  f'<path d="{demi.trazo("-", x0 + a1, base, tam, -1)}" fill="{acento}"/>{etiqueta}')
        lema = (f'<path d="{negra.trazo(lema1, x0 + 4, 160, 19, 1.2)}" fill="{texto}"/>'
                f'<path d="{negra.trazo(lema2, x0 + 4, 184, 19, 1.2)}" fill="{sub}"/>')
        ancho = int(max(xe + ae, x0 + 4 + negra.ancho(lema2, 19, 1.2)) + 30)
        cuerpo = f'<g transform="translate(10,10)">{simbolo(fondo)}</g>{nombre}{lema}'
        (salida / f"blaro-udit-udit-horizontal-{tema}.svg").write_text(svg(ancho, 220, cuerpo, fondo), encoding="utf-8")

        # Con la firma «hecho por Blaro Studio»
        fy = 272
        ah = book.ancho("hecho por", 24, 0.5)
        xs = x0 + 4 + ah + 14
        firma = (f'<rect x="{x0 + 4}" y="208" width="{ancho - x0 - 34}" height="4" fill="{acento}"/>'
                 f'<path d="{book.trazo("hecho por", x0 + 4, fy, 24, 0.5)}" fill="{sub}"/>'
                 f'<g transform="translate({xs:.1f},{fy - 27}) scale(0.34)">{simbolo_blaro_studio()}</g>'
                 f'<path d="{demi.trazo("Blaro Studio", xs + 40, fy, 24, 0.5)}" fill="{texto}"/>')
        (salida / f"blaro-udit-udit-con-firma-{tema}.svg").write_text(
            svg(ancho, 300, cuerpo + firma, fondo, "Blaro-UDIT, hecho por Blaro Studio"), encoding="utf-8")
    print("hecho")


if __name__ == "__main__":
    main()
