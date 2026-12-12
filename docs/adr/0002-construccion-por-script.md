# ADR-0002 · Construcción con una receta propia en Bash

- Estado: aceptada · 12/12/2026

## Contexto
El enunciado propone live-build o Cubic, «a justificar», y exige que la ISO se construya desde cero con la receta del repositorio, **sin pasos manuales** (criterio de aceptación), y de forma automática en cada cambio aprobado.

## Opciones
| Opción | A favor | En contra |
|---|---|---|
| **Cubic** | Fácil, visual, parte de la ISO oficial | Es interactivo: cada ISO se hace a mano en ventanas. Incumple el criterio y no se puede automatizar en la CI. Arrastra la marca y el instalador de Ubuntu |
| **live-build (Debian)** | Declarativo, maduro | Pensado para Debian; construir Ubuntu 24.04 con él da problemas (casper frente a live-boot, nombres de paquetes) |
| **livecd-rootfs (Ubuntu)** | Es lo que usa Canonical | Acoplado a su infraestructura (Launchpad, capas de squashfs, snaps) |
| **Receta propia** (debootstrap + chroot + casper + squashfs + xorriso) | Cada paso es explícito y se entiende; corre igual en WSL, en un PC y en GitHub Actions; control total de la marca | Hay que mantener el script |

## Decisión
Receta propia en `build/build-iso.sh`, siguiendo el método documentado por la comunidad de Ubuntu (*LiveCDCustomizationFromScratch*). Es la base de un proyecto docente: que cada paso se vea y se pueda explicar es una ventaja.

Pasos: paquetes propios → debootstrap (con caché) → chroot con `chroot-setup.sh` → ganchos opcionales → squashfs (xz) → GRUB (BIOS con `eltorito.img`; UEFI con shim y GRUB firmados en una partición EFI añadida) → xorriso (ISO híbrida con MBR y GPT).

## Consecuencias
- Arranca con Secure Boot activo sin firmar nada propio, porque se usan los binarios firmados de Ubuntu.
- La misma ISO vale para Ventoy, para grabar con `dd`/balenaEtcher/Rufus y para máquinas virtuales.
- Reproducibilidad: misma receta, mismas versiones fijadas de las herramientas externas (SHA256). Las versiones de los paquetes de Ubuntu cambian con las actualizaciones; para fijarlas del todo se puede apuntar `BASE_MIRROR` a `snapshot.ubuntu.com` (mejora futura).
