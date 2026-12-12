# Logo de Blaro-UDIT

Diseño de **Blaro Studio** (12/12/2026). Versión elegida: `v2/`.

## La idea

- **Símbolo:** un engranaje amarillo de 8 dientes con una **U** maciza recortada en negro. El hueco de la U es la cara del robot: dos ojos ovalados con un brillo blanco.
- **Guiño a UDIT:** la U de la universidad, con los brazos cortados en recto, y el amarillo (`#eee865`) y el negro (`#181818`) de su web. No reproduce el logotipo de UDIT, que es marca registrada: el logo oficial va aparte, en `artwork/src/udit-provisional.svg`, hasta que la universidad lo autorice.
- **Guiño a Blaro Studio:** el borde del engranaje lleva el color de la sombra dura del rótulo de Blaro Studio (amarillo tostado `#7d7a2c` sobre fondo oscuro, negro sobre fondo claro). Las versiones con firma añaden «hecho por Blaro Studio» con su rótulo.
- **Nombre:** «blaro-UDIT» en una sola familia tipográfica (URW Gothic). El lema es corto, «ROBOT OS · ROBITA-LAB», para que no parezca una marca oficial de la universidad.
- Se lee bien como icono desde 32 px, y a 16 px se reconoce la U en el engranaje (`v2/iconos-pequenos.png`).

## Ficheros (`v2/`)

| Fichero | Para qué |
|---|---|
| `simbolo-oscuro` / `simbolo-claro` | Icono del sistema, avatar, favicon |
| `horizontal-oscuro` / `-claro` | Cabeceras, documentos, presentaciones |
| `horizontal-oscuro-sin-fondo` | Encima de otra imagen (Plymouth, GRUB, LightDM) |
| `con-firma-oscuro` / `-claro` | Con «hecho por Blaro Studio» |
| `vertical-oscuro` / `-claro` | Portadas y pantallas de inicio |
| `icono-16` … `icono-128` | Prueba de tamaños pequeños |

Los SVG llevan el texto convertido a trazos: se ven igual en cualquier equipo, sin instalar fuentes.

La distribución usa `artwork/src/blaro-udit.svg` (copia de `horizontal-oscuro-sin-fondo.svg`) y `artwork/src/blaro-udit-simbolo.svg` (copia de `simbolo-oscuro.svg`); `artwork/generate.sh` saca de ahí los PNG de Plymouth, GRUB, LightDM y el icono.

## Regenerarlo

```
python hacer_logo_v2.py URWGothic-Demi.otf URWGothic-Book.otf .
```

Las fuentes vienen con Ubuntu en `/usr/share/fonts/opentype/urw-base35/` (paquete `fonts-urw-base35`). Necesita `fontTools` (`pip install fonttools`). Los PNG se sacan con `rsvg-convert`. Después, copiar los dos SVG a `artwork/src/` como se indica arriba.

## Historia del diseño

En `descartados/` están los intentos anteriores, en orden:

1. Tuerca ámbar con una B de circuito (`blaro-udit-*`). Gustaba, pero no recordaba a UDIT.
2. Colores de UDIT con la B maciza (`blaro-udit-udit-*`). La B pesaba demasiado.
3. Cuatro propuestas (`propuestas/comparativa.png`).
4. La U con cara dentro de un engranaje sobre una placa (`blaro-udit-u-*`). La crítica que llevó a la v2: demasiadas capas, engranaje de «Ajustes», UDIT repetido, tres tipografías y un lema con el nombre oficial de la universidad.
5. **v2:** engranaje de 8 dientes con la U recortada, sin relieve, borde del color de Blaro Studio, ojos con brillo y «UDIT» en mayúsculas.
