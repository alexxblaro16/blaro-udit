# Registro de cambios

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/). Versionado [semántico](https://semver.org/lang/es/): MAYOR.MENOR.PARCHE.

Plan de versiones hasta la 1.0 (una por fase del proyecto):

| Versión | Fase | Hito |
|---|---|---|
| 0.1.0 | 1. Requisitos y diseño | Documento de diseño aprobado, receta y estructura del repositorio |
| 0.2.0 | 2. ISO base con identidad | La ISO arranca en una máquina virtual con los logos |
| 0.3.0 | 3. Perfil Robot | ROS 2 funcionando y comunicación con un Arduino |
| 0.4.0 | 4. Perfiles Redes, Seguridad y Aula | Metapaquetes y repositorio APT operativo |
| 0.5.0 | 5. USB y mini PC | Persistencia con Ventoy e instalación en disco |
| 1.0.0 | 6. Entrega | Métricas frente a Kali, manual y demostración |

## [Sin publicar]

### Añadido
- Estructura del repositorio, licencia GPL-3.0 y configuración de la construcción (`config/build.conf`).
- Identidad visual provisional en SVG (UDIT, ROBITA-LAB y Blaro-UDIT) y generador de imágenes (`artwork/generate.sh`): fondos de GRUB y escritorio, logos de Plymouth y fuentes de GRUB.
- Paquete `udit-branding`: tema de GRUB, animación de Plymouth con los dos logos, fondo de LightDM, `/etc/os-release`, `/etc/lsb-release`, `/etc/issue` y mensaje de bienvenida, apartando los de Ubuntu con `dpkg-divert`.
- Paquete `udit-base`: repositorios de ROS 2, VSCodium, Firefox (.deb de Mozilla) y Metasploit con sus claves; sin snaps; comandos `blaro-perfil` y `blaro-ayuda`.
- Metapaquetes `udit-robot`, `udit-redes`, `udit-seguridad` y `udit-aula`.
- `udit-robot`: reglas udev para Arduino (`/dev/arduino/<serie>`), `blaro-robot-check` y `blaro-ia`.
- `udit-seguridad`: aviso de uso exclusivo en el laboratorio la primera vez que se abre una herramienta de ataque; lanzadores de Burp Suite Community y OWASP ZAP que los descargan de su web oficial.
- Paquetes de apoyo `udit-arduino-cli` (1.6.0) y `udit-llama-cpp` (b13171), con suma SHA256 comprobada.
- Receta de la ISO (`build/build-iso.sh`): debootstrap de Ubuntu 24.04, chroot, squashfs, GRUB para BIOS y UEFI con Secure Boot e ISO híbrida con xorriso.
- Variantes de ISO `aula` y `robot`.
