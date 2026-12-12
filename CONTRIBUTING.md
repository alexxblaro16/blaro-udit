# Cómo colaborar en Blaro-UDIT

Blaro-UDIT es un proyecto continuo de UDIT · ROBITA-LAB: la v1.0 es solo el principio. Esta guía explica cómo publicar la v1.1, la v2.0 y las siguientes sin depender de quien la empezó.

## Antes de empezar

1. Lee el [documento de requisitos y diseño](docs/01-requisitos-y-diseno.md) y las [decisiones (ADR)](docs/adr/). Si un cambio contradice una decisión, escribe un ADR nuevo que la sustituya; no la borres.
2. Prepara un Ubuntu 24.04 o posterior (vale WSL2) con las herramientas del [README](README.md#construir-la-iso).

## Cambios habituales

| Quiero… | Qué tocar |
|---|---|
| Añadir una herramienta a un perfil | La línea `Depends:` de `packages/udit-<perfil>/DEBIAN/control` |
| Cambiar logos o fondos | Los SVG de `artwork/src/` (las imágenes se generan solas) |
| Cambiar qué va dentro de la ISO | `config/variants/<variante>.list` |
| Cambiar el menú de arranque de la ISO | `build/grub-live.cfg` |
| Añadir un paso dentro de la imagen | Un script `build/hooks/NN-nombre.chroot` |

Una herramienta que no esté en Ubuntu 24.04 se empaqueta como `packages/udit-<nombre>/` con un `.preparar` que la descarga de su web oficial y comprueba su SHA256 (ver `udit-arduino-cli`). Comprueba siempre que su licencia permite redistribuirla; si no, haz un lanzador que la descargue en el equipo del usuario (ver `burpsuite` en `udit-seguridad`).

## Flujo de trabajo

1. Rama desde `main`: `feature/<tema>`, `fix/<tema>` o `docs/<tema>`.
2. Commits pequeños en español, en imperativo: «Añade iperf3 al perfil de redes».
3. Antes de abrir la PR:
   ```bash
   make pruebas          # comprobaciones estáticas
   make paquetes         # los .deb se construyen
   make iso              # (si tocas la receta o los paquetes) la ISO arranca en una máquina virtual
   ```
4. Pull request con qué cambia, por qué y cómo se ha probado. La revisa otra persona del laboratorio.
5. Al fusionar en `main`, la integración continua construye los paquetes y la ISO.

## Publicar una versión

1. Sube la versión en `VERSION` siguiendo el versionado semántico:
   - PARCHE (1.0.1): arreglos sin cambios visibles.
   - MENOR (1.1.0): herramientas nuevas o mejoras compatibles.
   - MAYOR (2.0.0): cambio de base (por ejemplo, Ubuntu 26.04 o un ROS 2 nuevo) o de perfiles.
2. Pasa lo de «Sin publicar» del [CHANGELOG](CHANGELOG.md) a la nueva versión, con fecha.
3. Etiqueta: `git tag -a v1.1.0 -m "Blaro-UDIT 1.1.0"` y `git push --tags`. La integración continua publica la ISO y actualiza el repositorio APT; los equipos instalados la reciben con `sudo apt upgrade`.

## Normas

- Nada de marcas ni logos de Ubuntu (lo prohíbe su política de marcas para derivadas). `tests/estaticas.sh` lo comprueba.
- Las herramientas de ataque solo se usan en el laboratorio y en redes autorizadas.
- No subas claves privadas: la de firma del repositorio APT vive solo en los secretos de GitHub de ROBITA-LAB.
