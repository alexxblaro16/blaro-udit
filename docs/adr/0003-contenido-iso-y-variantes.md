# ADR-0003 · Variantes de la ISO, seguridad fuera de la ISO y sin snaps

- Estado: aceptada · 12/12/2026

## Contexto
Metas: ISO del perfil Aula < 4 GB; perfil Robot < 6 GB instalado y < 400 MB de RAM en reposo, y sin escritorio. OpenVAS (con su base de vulnerabilidades) y Metasploit pesan más de 1 GB entre los dos.

## Decisión
- **Variante `aula`**: `udit-branding`, `udit-base`, `udit-robot`, `udit-redes`, `udit-aula`. Es la ISO de clase y la que se instala en el mini PC del laboratorio.
- **Variante `robot`**: solo `udit-branding`, `udit-base` y `udit-robot`, arranque en `multi-user.target` (sin escritorio) y SSH.
- **`udit-seguridad`** se instala desde el repositorio APT (`blaro-perfil instalar seguridad`). Las listas están en `config/variants/*.list`.
- Escritorio **XFCE** con **LightDM** (frente a LXQt + SDDM: LightDM con `lightdm-gtk-greeter` es más fácil de tematizar y XFCE está más probado en Ubuntu).
- **Sin snaps**: se purga `snapd` y se fija con prioridad negativa. Firefox viene del repositorio .deb de Mozilla.
- Instalación con `--no-install-recommends` durante la construcción: se añade solo lo que hace falta.

## Consecuencias
- Un mismo menú de arranque ofrece «modo robot» también en la ISO aula.
- `blaro-perfil modo robot|aula` cambia el arranque de un sistema instalado.
