# Blaro-UDIT

**La distribución Linux del robot de UDIT · ROBITA-LAB.** Basada en Ubuntu 24.04 LTS con ROS 2 Jazzy, ligera, arrancable desde USB (Ventoy, con persistencia) e instalable en el mini PC del robot. Lleva perfiles por asignatura y los logos de UDIT y ROBITA-LAB desde el primer segundo del arranque.

> Estado: **v0.1 en desarrollo** (fase 1, requisitos y diseño, y primeras ISO). Los logos son **provisionales**: el oficial de UDIT necesita la autorización del área de comunicación de la universidad.

## Qué es y para qué

| | Blaro-UDIT | Kali Linux |
|---|---|---|
| Propósito | Cerebro del robot social + aula | Auditoría de seguridad |
| ROS 2 | Jazzy integrado y probado | No |
| Herramientas | Selección curada por perfil | Más de 600 |
| Perfiles | `udit-robot`, `udit-redes`, `udit-seguridad`, `udit-aula`, `udit-branding` | Metapaquetes genéricos |
| Identidad | UDIT · ROBITA-LAB | Kali |

Las cifras de memoria, disco y arranque frente a Kali se miden en la misma máquina virtual: ver [docs/pruebas](docs/pruebas/).

## Perfiles

| Paquete | Prioridad | Contenido |
|---|---|---|
| `udit-robot` | 1 | ROS 2 Jazzy (ros-base), colcon, rosdep, rclpy, arduino-cli + pyserial + reglas udev, PipeWire/ALSA, espeak-ng, OpenCV, llama.cpp, SSH, Git. Voz neuronal y RAG con `blaro-ia instalar` |
| `udit-redes` | 2 | Wireshark, tshark, nmap, tcpdump, iperf3, mtr, traceroute, dig/nslookup, arp-scan… |
| `udit-seguridad` | 2 | ufw/nftables, Suricata, Lynis, fail2ban, OpenVAS (gvm), OpenSSH · Metasploit, Burp Suite Community, OWASP ZAP, John, Hydra, aircrack-ng · Autopsy/Sleuth Kit, pandas |
| `udit-aula` | 3 | XFCE + LightDM, Firefox (.deb), VSCodium, guías de las asignaturas |
| `udit-branding` | 1 | GRUB, Plymouth, LightDM, fondo, `/etc/os-release`, `/etc/issue`, bienvenida |
| `udit-base` | — | Repositorios (ROS 2, VSCodium, Mozilla, Metasploit), entorno, `blaro-perfil`, `blaro-ayuda` |

En un equipo ya instalado: `blaro-perfil` lista los perfiles y `blaro-perfil instalar seguridad` añade uno.

## Construir la ISO

Necesita un Ubuntu (24.04 o posterior; vale WSL2 en Windows) con permisos de administrador:

```bash
sudo apt install debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin \
  mtools dosfstools dpkg-dev librsvg2-bin imagemagick fonts-dejavu-core
make iso                 # variante aula (escritorio + robot + redes)
make iso VARIANT=robot   # variante robot (sin escritorio)
```

La ISO queda en `out/` con su suma SHA256. Todo el proceso está en [`build/build-iso.sh`](build/build-iso.sh) y no tiene pasos manuales. Más detalle en [docs/manual/construir.md](docs/manual/construir.md).

## Estructura

```
config/      versión, base, variantes de la ISO
build/       receta de construcción (debootstrap, chroot, squashfs, GRUB, xorriso)
packages/    paquetes .deb: un directorio por perfil (los metapaquetes solo tienen DEBIAN/control)
artwork/     logos y fondos en SVG y el script que genera las imágenes
apt/         repositorio APT propio (reprepro, publicado en GitHub Pages)
tests/       pruebas automáticas y medición de métricas
docs/        requisitos y diseño, decisiones (ADR), diario, manual, pruebas
```

## Documentación

- [Requisitos y diseño](docs/01-requisitos-y-diseno.md) (entregable 1)
- [Decisiones de arquitectura (ADR)](docs/adr/)
- [Diario del proyecto](docs/diario.md)
- [Manual](docs/manual/)
- [CHANGELOG](CHANGELOG.md) · [Cómo colaborar](CONTRIBUTING.md)

## Licencia

Código y recetas: [GPL-3.0](LICENSE). Documentación: CC BY-SA 4.0. Los logos de UDIT y ROBITA-LAB **no** están bajo estas licencias: son marcas de sus titulares. Cada herramienta incluida conserva su propia licencia.

Proyecto de investigación de UDIT · ROBITA-LAB. Responsable inicial: Alejandro Blanco Rodríguez.
