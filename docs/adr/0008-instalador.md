# ADR-0008 · Instalador gráfico Calamares

- Estado: aceptada · 12/12/2026

## Contexto
Hay que instalar Blaro-UDIT en el disco del mini PC y que arranque sin el USB. El instalador de Ubuntu 24.04 (`ubuntu-desktop-bootstrap`, de Subiquity) va en snap, lleva la marca de Ubuntu y está ligado a sus ISO.

## Decisión
**Calamares**, el instalador que usan muchas derivadas (Lubuntu, KDE neon, Manjaro…), con configuración y marca propias en el paquete `udit-instalador`:

- Pasos: bienvenida, idioma y zona (Madrid), teclado (español), particiones (borrar disco, junto a otro sistema o manual; cifrado opcional), usuario.
- Copia el `filesystem.squashfs` del USB al disco, genera el initramfs y quita lo que solo sirve en vivo (casper, el propio instalador).
- El usuario queda en los grupos `dialout` (Arduino), `audio`, `video` y `wireshark`; SSH activado.
- GRUB con el tema de Blaro-UDIT (lo configura `udit-branding` en `/etc/default/grub.d`).

## Consecuencia aceptada
Con Secure Boot, el GRUB firmado de Ubuntu busca su configuración en `EFI/ubuntu`, así que el identificador del cargador en la partición EFI es `ubuntu`. Solo se ve en el menú de arranque del firmware (F12); en pantalla durante el arranque solo aparece Blaro-UDIT. Linux Mint hace lo mismo. Alternativa futura: firmar un GRUB propio con una clave MOK.

## Alternativas descartadas
- Subiquity/ubuntu-desktop-bootstrap: snap, marca de Ubuntu.
- Instalador propio en Bash: más control, pero reinventa particionado y cifrado; queda como opción para la variante robot sin escritorio.
