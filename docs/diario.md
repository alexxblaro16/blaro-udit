# Diario del proyecto

Registro cronológico de lo que se ha hecho, lo que ha fallado y por qué se ha decidido cada cosa. Es la base de la memoria del proyecto (y de un posible TFG). Las decisiones formales están en [adr/](adr/).

## Sábado 12/12/2026 · Fase 1 y arranque de la fase 2

**Punto de partida.** Enunciado «Requisitos del proyecto: Distribución Linux UDIT · ROBITA-LAB» (v4, 28/10/2026, Danilo). Responsable inicial: Alejandro Blanco. Plazo: todo listo el martes 15/12. Nombre elegido: **Blaro-UDIT**. Logos provisionales.

**Investigación previa.**
- Cubic es una herramienta gráfica sobre una ISO existente: cada ISO se hace a mano. Choca con el criterio «sin pasos manuales» → receta propia (ADR-0002).
- El live-build de Debian no está pensado para Ubuntu y el de Canonical (livecd-rootfs) depende de su infraestructura. La guía *LiveCDCustomizationFromScratch* de Ubuntu y el proyecto *live-custom-ubuntu-from-scratch* describen el método con debootstrap + casper.
- Persistencia con Ventoy: Ubuntu usa la etiqueta `casper-rw`. Hay informes de que en 24.04 no se activa sola → probar pronto y añadir una entrada de menú con `persistent`.
- Licencias: Burp Suite Community no se puede redistribuir (se descarga al usarlo); VS Code es privativo (VSCodium); Metasploit no está en Ubuntu (repositorio de Rapid7); `gvm` (OpenVAS) sí está en *universe*.
- El límite de 4 GB de la ISO no deja meter todos los perfiles → variantes y seguridad por APT (ADR-0003).

**Entorno de trabajo.** Windows 11 con WSL2 (Ubuntu 26.04, 16 núcleos, ~950 GB libres) para construir; VirtualBox 7.2 para probar; USB con Ventoy para la prueba real. La construcción se hace en `/var/tmp` dentro de WSL, porque en `/mnt/c` (NTFS) no funcionan los permisos ni los dispositivos del chroot.

**Hecho.**
- Estructura del repositorio, licencia, `config/build.conf`, variantes.
- Logos provisionales en SVG y generador de pantallas (`artwork/generate.sh`). Primer fallo: «ROBITA-LAB» se pisaba porque el guion estaba colocado a mano; se arregló con un `tspan` para que el texto fluya.
- Paquetes: `udit-branding` (GRUB, Plymouth, LightDM, os-release con `dpkg-divert`), `udit-base`, los cuatro metapaquetes, `udit-arduino-cli` y `udit-llama-cpp` (binarios oficiales con SHA256).
- `blaro-robot-check` (prueba del perfil Robot), `blaro-ia` (voz e IA local), `blaro-perfil`, `blaro-ayuda`, aviso de «solo laboratorio».
- Receta de la ISO (`build/build-iso.sh`) y documento de requisitos y diseño con 7 ADR.

### Primera ISO (12/12, mediodía)

- **Primera construcción completa:** ~25 min (debootstrap, perfiles robot + redes + aula, squashfs xz). ISO aula de **1,8 GB** (meta: < 4 GB).
- **Fallo 1:** en el paso de GRUB, `cp` no encontraba `shimx64.efi.signed`. Es un enlace de `update-alternatives` con **ruta absoluta**: dentro del chroot apunta a `/usr/lib/shim/…`, pero visto desde fuera apunta al sistema anfitrión. Solución: copiar el fichero real (`shimx64.efi.signed.latest`). Para no repetir 25 minutos, se añadió `DESDE=N` para reanudar la construcción en un paso.
- **Prueba en VirtualBox (UEFI):** se ven el **menú de GRUB con los logos** y la **animación de Plymouth** con UDIT y ROBITA-LAB, y se llega al **inicio de sesión con el fondo propio**. Las tres pantallas del requisito de identidad funcionan a la primera.
- **Fallo 2:** la barra de la opción elegida en GRUB no salía (el estilo *pixmap* necesita las 9 piezas, no solo 3) → el texto elegido quedaba oscuro sobre fondo oscuro.
- **Fallo 3:** la sesión en vivo no entraba sola. casper configura el inicio automático en LightDM, pero sin `user-session` LightDM no sabe qué escritorio abrir (en Ubuntu lo pone el paquete de cada sabor). Solución: `50-blaro-udit.conf` en `udit-aula` con `user-session=xfce`.
- **Fallo 4:** el indicador de idioma del inicio de sesión mostraba «[language_code]»: quitado.
- **Pendiente:** el arranque en vivo tardó unos 5 minutos en la VM. Para investigarlo se añade un puerto serie a la VM (`--uart1 … file`) y se vuelca la salida de `systemd-analyze` a `/dev/ttyS0`, que acaba en un fichero de Windows.
