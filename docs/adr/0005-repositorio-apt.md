# ADR-0005 · Repositorio APT con reprepro en GitHub Pages

- Estado: aceptada · 12/12/2026

## Contexto
Los equipos instalados deben actualizarse con `sudo apt upgrade`, sin servidor propio ni coste.

## Decisión
- Se genera con **reprepro** (`apt/conf/distributions`, suite `noble`, componente `main`) y se firma con una clave GPG propia de Blaro-UDIT.
- Se publica en **GitHub Pages** (rama `gh-pages`) en `https://alexxblaro16.github.io/blaro-udit/apt` (cambiará al transferir el repositorio a ROBITA-LAB).
- La clave pública va en `udit-base` (`/usr/share/keyrings/blaro-udit.gpg`); la privada solo en los secretos de GitHub (`APT_GPG_PRIVATE_KEY`) y en una copia del responsable.

## Alternativas
- *Releases* de GitHub como repositorio plano: admite ficheros grandes, pero es menos estándar y más difícil de mantener.
- Launchpad PPA: exige paquetes fuente y su infraestructura.
- Servidor propio o Cloudflare: coste y mantenimiento.

## Consecuencias
- Límite de 100 MB por fichero: ningún paquete propio puede pasar de ahí (por eso ZAP y los modelos de IA se descargan aparte).
