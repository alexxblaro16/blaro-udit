# ADR-0004 · Licencias y herramientas que Ubuntu no trae

- Estado: aceptada · 12/12/2026

## Contexto
Varias herramientas obligatorias no están en los repositorios de Ubuntu 24.04 o tienen licencias que no permiten redistribuirlas dentro de una ISO.

## Decisión
| Herramienta | Licencia | Cómo llega |
|---|---|---|
| ROS 2 Jazzy | Apache-2.0 | Repositorio oficial de Open Robotics |
| arduino-cli | GPL-3.0 | Paquete propio `udit-arduino-cli` con el binario oficial (SHA256 publicado por Arduino) |
| llama.cpp | MIT | Paquete propio `udit-llama-cpp` con la compilación oficial (SHA256 fijado en el repositorio) |
| VSCodium | MIT | Repositorio oficial de VSCodium (en lugar de VS Code, que es privativo) |
| Firefox | MPL-2.0 | Repositorio .deb oficial de Mozilla |
| Metasploit Framework | BSD-3 (+ componentes) | Repositorio oficial de Rapid7 |
| Burp Suite Community | Privativa (PortSwigger) | **No se redistribuye**: el lanzador `burpsuite` lo descarga de portswigger.net la primera vez |
| OWASP ZAP | Apache-2.0 | Se descarga de GitHub la primera vez (unos 250 MB; no cabe en el límite de 100 MB por fichero de GitHub Pages) |
| Vosk, faster-whisper, Piper, Chroma, FAISS | Apache-2.0 / MIT | PyPI, con `blaro-ia instalar` en `/opt/blaro-ia` |

Licencia del proyecto: **GPL-3.0** para el código (la de muchas herramientas que empaqueta y garantiza que las mejoras sigan siendo libres), **CC BY-SA 4.0** para la documentación. Los logos de UDIT y ROBITA-LAB quedan fuera: son marcas de sus titulares.

## Consecuencias
- Las claves de los repositorios externos están versionadas en `packages/udit-base/usr/share/keyrings`.
- Si una clave caduca (le pasó a ROS en 2025), basta con actualizarla en `udit-base` y publicar una versión de parche.
