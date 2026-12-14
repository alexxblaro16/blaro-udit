# Blaro-UDIT · Documento de requisitos y diseño

| | |
|---|---|
| Proyecto | Distribución Linux UDIT · ROBITA-LAB (enunciado v4, 28/10/2026, Danilo) |
| Nombre de la distribución | **Blaro-UDIT** (`ID=blaro-udit`) |
| Responsable inicial | Alejandro Blanco Rodríguez |
| Versión del documento | 0.1 · 12/12/2026 |
| Entregable | 1 (fase 1: requisitos y diseño) |

## 1. Contexto y objetivo

ROBITA-LAB es el laboratorio de UDIT donde se trabaja con **UDITO**, el robot de la universidad, al que se quiere dar «vida»: que oiga, hable, razone con un modelo de IA local y mueva sus partes con Arduinos coordinados por ROS 2. Blaro-UDIT es el sistema operativo de su cerebro (un mini PC x86_64) y, a la vez, la distribución de las asignaturas de Sistemas Operativos, Redes y Seguridad.

La v1.0 debe:

1. Funcionar en el **mini PC instalada en disco** y desde **USB** (en vivo y con persistencia).
2. Tener **ROS 2 funcionando** (prioridad número uno).
3. Incluir una **selección curada** de herramientas de redes y hacking ético, no las más de 600 de Kali.
4. Mostrar los logos de **UDIT y ROBITA-LAB desde el primer segundo** del arranque.
5. Superar a Kali en lo que necesita la universidad: **menos peso, ROS 2 integrado, perfiles por asignatura e identidad propia**, demostrado con números.
6. Poder **mantenerse y crecer** después: cualquiera puede publicar la v1.1, la v2.0…

Fuera de la v1.0: la Jetson Orin (opcional, fase posterior; ver §10) y la Jetson Nano clásica (excluida: se quedó en Ubuntu 18.04).

## 2. Requisitos

Cada requisito sale del enunciado y tiene una forma de comprobarlo. Los identificadores se usan en el informe de pruebas.

### 2.1 Funcionales

| ID | Requisito | Cómo se comprueba |
|---|---|---|
| RF-01 | La ISO se construye desde cero con la receta del repositorio, sin pasos manuales | `make iso` en un equipo limpio y en la integración continua |
| RF-02 | Arranca desde USB con Ventoy en el mini PC | Demostración y foto |
| RF-03 | Con persistencia, los cambios se conservan entre arranques | Crear un fichero, reiniciar, comprobar que sigue |
| RF-04 | Se instala en el disco del mini PC y arranca sin el USB | Instalación y arranque sin USB |
| RF-05 | Logos de UDIT y ROBITA-LAB en el menú de arranque, la carga y el inicio de sesión | Capturas de GRUB, Plymouth y LightDM |
| RF-06 | ROS 2 Jazzy: `talker` y `listener` se comunican | `blaro-robot-check` |
| RF-07 | Un Arduino por USB se detecta y responde por puerto serie | `blaro-robot-check --serie` con el sketch de eco de `tests/arduino/` |
| RF-08 | Las herramientas de redes y seguridad se ejecutan | `tests/herramientas.sh` |
| RF-09 | Un equipo instalado recibe una actualización de prueba con `sudo apt upgrade` | Publicar la versión x.y.z+1 de un paquete y actualizar |
| RF-10 | No aparece ninguna marca ni logo de Ubuntu | `tests/sin-ubuntu.sh` y revisión visual |
| RF-11 | Cada perfil es un metapaquete instalable por separado | `apt install udit-<perfil>` en un sistema mínimo |
| RF-12 | El perfil Robot se instala sin escritorio | Variante `robot` y `apt install udit-robot` sin X |
| RF-13 | Aviso de uso solo en laboratorio al abrir por primera vez una herramienta de ataque | Abrir `msfconsole` con un usuario nuevo |

### 2.2 No funcionales (metas medibles)

Se miden en la **misma máquina virtual** con Blaro-UDIT y con Kali Linux. Valores orientativos del enunciado:

| ID | Métrica | Robot | Aula | Medida |
|---|---|---|---|---|
| RNF-01 | RAM en reposo | < 400 MB | < 900 MB | `free -m` tras 2 min sin uso |
| RNF-02 | Disco instalado | < 6 GB | < 12 GB | `df -h /` tras instalar |
| RNF-03 | Tiempo de arranque | < 30 s | < 45 s | `systemd-analyze` |
| RNF-04 | Tamaño de la ISO | — | < 4 GB | Tamaño del fichero |
| RNF-05 | ROS 2 operativo | talker/listener en < 5 min desde el primer arranque | — | Prueba cronometrada |

### 2.3 De mantenimiento

| ID | Requisito | Solución |
|---|---|---|
| RM-01 | Repositorio Git de ROBITA-LAB | Empieza en `github.com/alexxblaro16/blaro-udit` y se transfiere a la organización de ROBITA-LAB cuando exista (GitHub mantiene la redirección) |
| RM-02 | Metapaquetes por perfil | `packages/udit-*` |
| RM-03 | Repositorio APT propio | reprepro + GitHub Pages (ADR-0005) |
| RM-04 | Versionado semántico y CHANGELOG | `VERSION`, `CHANGELOG.md`, etiquetas `vX.Y.Z` |
| RM-05 | Construcción automática | GitHub Actions: paquetes en cada cambio, ISO en cada etiqueta |
| RM-06 | Guía para colaboradores | `CONTRIBUTING.md` |
| RM-07 | Licencia definida | GPL-3.0 (código), CC BY-SA 4.0 (documentación); logos fuera |

## 3. Decisiones principales

El detalle y las alternativas descartadas de cada una están en [docs/adr](adr/).

| Decisión | Elección | Motivo | ADR |
|---|---|---|---|
| Sistema base | Ubuntu 24.04 LTS (noble), instalación mínima con `debootstrap --variant=minbase` | Única plataforma oficial de ROS 2 Jazzy; soporte hasta 2029 | [0001](adr/0001-base-ubuntu-noble-ros-jazzy.md) |
| ROS 2 | Jazzy Jalisco, `ros-base` + nodos de demostración | Soporte hasta mayo de 2029 (Humble acaba en mayo de 2027) | [0001](adr/0001-base-ubuntu-noble-ros-jazzy.md) |
| Núcleo | `linux-image-generic-hwe-24.04` | Los mini PC recientes necesitan controladores nuevos (wifi, gráficos) | [0001](adr/0001-base-ubuntu-noble-ros-jazzy.md) |
| Herramienta de construcción | **Receta propia en Bash** (debootstrap + casper + squashfs + xorriso), en vez de live-build o Cubic | Cubic es interactivo (incumple RF-01); el live-build de Debian no construye bien Ubuntu y el de Ubuntu (livecd-rootfs) está ligado a su infraestructura | [0002](adr/0002-construccion-por-script.md) |
| Arranque | GRUB para BIOS y UEFI; en UEFI, shim y GRUB **firmados** | Arranca con Secure Boot activado, sin tocar la BIOS del mini PC | [0002](adr/0002-construccion-por-script.md) |
| Formato USB | ISO híbrida (xorriso), compatible con Ventoy y con grabación directa | Los alumnos ya usan Ventoy; persistencia con `casper-rw` | [0003](adr/0003-contenido-iso-y-variantes.md) |
| Contenido de la ISO | Dos variantes: **aula** (escritorio + robot + redes) y **robot** (sin escritorio) | El perfil de seguridad (OpenVAS, Metasploit) pasaría de 4 GB: se instala por APT | [0003](adr/0003-contenido-iso-y-variantes.md) |
| Escritorio | XFCE + LightDM | Ligero y maduro; LightDM admite tema propio | [0003](adr/0003-contenido-iso-y-variantes.md) |
| Sin snaps | Fuera `snapd`; Firefox en .deb de Mozilla | Menos memoria y arranque más rápido; los snaps no funcionan bien en un chroot ni en vivo | [0003](adr/0003-contenido-iso-y-variantes.md) |
| Herramientas que Ubuntu no trae | Repositorios oficiales (ROS, VSCodium, Mozilla, Rapid7) o paquetes propios que descargan el binario oficial y comprueban su SHA256 | Reproducible y verificable | [0004](adr/0004-licencias-y-herramientas-externas.md) |
| Burp Suite Community | Lanzador que lo descarga de PortSwigger al usarlo | Su licencia no permite redistribuirlo | [0004](adr/0004-licencias-y-herramientas-externas.md) |
| Editor | VSCodium | VS Code es privativo; VSCodium es su versión libre (MIT) y el enunciado la admite | [0004](adr/0004-licencias-y-herramientas-externas.md) |
| Repositorio APT | reprepro, firmado con GPG, publicado en GitHub Pages | Gratis, sin servidor propio, `apt upgrade` estándar | [0005](adr/0005-repositorio-apt.md) |
| IA local | llama.cpp (no Ollama), Vosk/faster-whisper, Piper/espeak-ng, Chroma/FAISS | llama.cpp pesa ~40 MB frente a más de 1 GB de Ollama con CUDA; en el mini PC todo va en CPU | [0006](adr/0006-ia-local.md) |
| Identidad | `ID=blaro-udit`, `ID_LIKE="ubuntu debian"`, `dpkg-divert` de los ficheros de Ubuntu | La política de marcas de Ubuntu no deja usar su marca en derivadas | [0007](adr/0007-identidad-y-marca.md) |

## 4. Arquitectura

```
                 ┌──────────────────────── repositorio Git ────────────────────────┐
                 │ config/  artwork/  packages/udit-*  build/  apt/  tests/  docs/   │
                 └───────┬───────────────────────┬──────────────────────┬─────────┘
                         │ packages/build.sh      │ build/build-iso.sh    │ apt/publicar.sh
                         ▼                        ▼                       ▼
                   paquetes .deb  ──────►  chroot Ubuntu 24.04  ──►  ISO híbrida   repositorio APT
                   (udit-*)                 + perfiles               (BIOS+UEFI)    (GitHub Pages)
                                                                        │                │
                                                       Ventoy / USB / VM │                │ apt upgrade
                                                                        ▼                ▼
                                             USB en vivo (+persistencia) ──► mini PC instalado
```

**Capas del sistema instalado:**

1. Ubuntu 24.04 mínimo + núcleo HWE + firmware.
2. `udit-branding` y `udit-base` (identidad, repositorios, entorno común).
3. Perfiles: `udit-robot` (siempre en el robot), `udit-redes`, `udit-seguridad`, `udit-aula`.
4. Modo de arranque: `blaro-perfil modo robot` (sin escritorio, `multi-user.target`) o `modo aula` (`graphical.target`).

## 5. Perfiles y herramientas

Origen: **U** = repositorios de Ubuntu 24.04; **R** = repositorio de ROS 2; **E** = repositorio oficial del fabricante; **P** = paquete propio de Blaro-UDIT con el binario oficial; **D** = se descarga al usarlo.

### udit-robot (prioridad 1)

| Herramienta | Origen | Uso en el robot |
|---|---|---|
| ROS 2 Jazzy (`ros-base`, demos) | R | Orquestador: nodos, tópicos y servicios |
| colcon, rosdep | R/U | Compilar paquetes ROS 2 y sus dependencias |
| Python 3 + rclpy | U/R | Lenguaje de los nodos |
| arduino-cli 1.6.0 + pyserial | P/U | Programar y hablar con los Arduinos; reglas udev `/dev/arduino/<serie>` |
| Vosk / faster-whisper | D (`blaro-ia instalar`) | Reconocimiento de voz |
| Piper / espeak-ng | D / U | Síntesis de voz |
| llama.cpp | P | Modelo de lenguaje local del «cerebro» (RAG) |
| Chroma / FAISS | D | Memoria del RAG |
| PipeWire / ALSA | U | Micrófono y altavoz |
| OpenCV | U | Visión por computador |
| Git, SSH | U | Código del robot y acceso remoto |

### udit-redes (prioridad 2)

Wireshark, tshark, nmap, tcpdump, iperf3, mtr, traceroute, dig/nslookup (U) y, además, arp-scan, netcat, ethtool, whois (U). Los usuarios del grupo `wireshark` capturan sin ser administradores.

### udit-seguridad (prioridad 2)

| Categoría | Herramientas | Origen |
|---|---|---|
| Defensa | ufw, nftables, Suricata, Lynis, fail2ban, OpenVAS/Greenbone (`gvm`), OpenSSH | U |
| Hacking ético (solo laboratorio) | Metasploit Framework | E (Rapid7) |
| | Burp Suite Community, OWASP ZAP | D (PortSwigger, GitHub de ZAP) |
| | John the Ripper, Hydra, aircrack-ng | U |
| Forense y datos | Autopsy, The Sleuth Kit, Python con pandas | U |

Suricata frente a Snort: Suricata está en los repositorios de Ubuntu 24.04, es multihilo y lee reglas de Snort.

### udit-aula (prioridad 3)

XFCE, LightDM, Firefox (E: Mozilla), VSCodium (E), editor y visor, NetworkManager, PipeWire, guías de las asignaturas (menú «Guías de las asignaturas» y `blaro-ayuda`).

### udit-branding (prioridad 1)

Ver §6.

## 6. Identidad visual

| Momento | Qué se ve | Cómo |
|---|---|---|
| Menú de arranque | Fondo con los logos de UDIT y ROBITA-LAB y menú propio | Tema de GRUB (`theme.txt`) en la ISO y en el sistema instalado |
| Carga del sistema | Los dos logos y una corona de puntos que gira | Tema de Plymouth en lenguaje de scripts |
| Inicio de sesión | Fondo con los logos | `lightdm-gtk-greeter` |
| Escritorio | Fondo y nombre | `udit-branding` + `blaro-fondo` |
| Terminal | Nombre del sistema y bienvenida | `/etc/os-release`, `/etc/issue`, `update-motd.d` |

El logo de UDIT es el **oficial** (`artwork/src/udit-oficial.png`, en blanco para fondo oscuro, envuelto en `udit.svg`). El de ROBITA-LAB sigue siendo **provisional** (`robita-lab.svg`): para cambiarlo basta con sustituir ese fichero y reconstruir, porque todas las pantallas se generan a partir de los SVG de `artwork/src`.

## 7. Mantenimiento

- **Repositorio Git:** todo lo necesario para reconstruir está versionado; nada se hace a mano.
- **Repositorio APT** `https://alexxblaro16.github.io/blaro-udit/apt` (pasará a la organización de ROBITA-LAB), firmado con una clave propia. Los equipos instalados lo tienen configurado por `udit-base` y se actualizan con `sudo apt upgrade`.
- **Integración continua (GitHub Actions):** en cada cambio construye los paquetes y pasa las pruebas estáticas; en cada etiqueta `vX.Y.Z` construye la ISO, la publica en *Releases* con su SHA256 y actualiza el repositorio APT.
- **Versiones:** semánticas, con CHANGELOG. Ubuntu 26.04 o un ROS 2 nuevo serán una versión mayor.

## 8. Riesgos

| Riesgo | Prob. | Impacto | Medida |
|---|---|---|---|
| La persistencia de Ventoy falla en 24.04 (hay informes) | Media | Alto | Probarla pronto (fase 2), no en la 5; menú con `persistent` explícito |
| La ISO pasa de 4 GB | Media | Medio | Seguridad fuera de la ISO; xz; sin snaps; medir en cada construcción |
| El mini PC tiene hardware muy nuevo | Media | Alto | Núcleo HWE, `linux-firmware`, modo seguro `nomodeset` |
| Secure Boot impide arrancar | Baja | Alto | shim y GRUB firmados |
| La clave del repositorio de ROS caduca (pasó en 2025) | Baja | Medio | Documentado en el manual; se renueva en `udit-base` |
| Metasploit o el feed de OpenVAS cambian de URL | Media | Bajo | Fuera de la ISO; repositorio del fabricante |
| Plazo corto (hasta el 15/12) | Alta | Alto | Fases solapadas y pruebas automáticas desde el principio |

## 9. Plan y fechas

Plazo fijado: todo listo el **martes 15/12/2026** para la entrega del 16/12.

| Fase | Versión | Fecha | Criterio de aprobación |
|---|---|---|---|
| 1. Requisitos y diseño | 0.1.0 | 12/12 | Este documento |
| 2. ISO base con identidad | 0.2.0 | 12-13/12 | Arranca en VirtualBox (BIOS y UEFI) con los logos en GRUB, Plymouth y LightDM |
| 3. Perfil Robot | 0.3.0 | 14/12 (hecha) | `blaro-robot-check` en verde; Arduino por serie |
| 4. Redes, Seguridad y Aula | 0.4.0 | 14/12 (hecha) | Metapaquetes instalables desde el repositorio APT; `apt upgrade` de prueba |
| 5. USB y mini PC | 0.5.0 | 14/12 (en VM; falta el hardware real) | Ventoy con persistencia; instalación en disco |
| 6. Pruebas y entrega | 1.0.0 | 14/12 (hecha) | Informe frente a Kali, manual, ensayo de la demostración |

## 10. Jetson Orin (fase posterior)

La Jetson Orin usa la base de NVIDIA (JetPack 6: Ubuntu 22.04 y ROS 2 Humble). Cómo convivirían ambas versiones de ROS 2 en el mismo robot:

- **Cada máquina con su ROS 2 nativo**: Jazzy en el mini PC y Humble en la Jetson. Se comunican por DDS en la misma red siempre que usen el mismo `ROS_DOMAIN_ID` y el mismo RMW (Cyclone DDS o Fast DDS en ambos). Entre Humble y Jazzy la comunicación funciona para mensajes cuya definición no haya cambiado, pero **no está garantizada oficialmente**: hay que probar los tipos que se usen y, si cambian, definir mensajes propios compartidos.
- **Alternativa robusta**: ejecutar en la Jetson un contenedor con ROS 2 Jazzy (imagen `ros:jazzy` para ARM64) con acceso a CUDA mediante el NVIDIA Container Toolkit, de modo que todo el robot hable Jazzy.
- Los perfiles de Blaro-UDIT ya son metapaquetes con `Architecture: all`; para la Jetson haría falta compilar `udit-arduino-cli` y `udit-llama-cpp` para ARM64 (con CUDA en llama.cpp) y una receta de imagen sobre Jetson Linux.

## 11. Preguntas abiertas resueltas

| Pregunta | Respuesta |
|---|---|
| Fechas de cada fase | Todo para el 15/12/2026 (§9) |
| Modelo del mini PC | Pendiente; la ISO usa el núcleo HWE para cubrir hardware reciente |
| Nombre de la distribución | Blaro-UDIT |
| Logo oficial de UDIT | Puesto el 14/12 (GRUB, Plymouth, escritorio y documentos); el de ROBITA-LAB sigue provisional |
| Repositorio de ROBITA-LAB | Empieza en la cuenta del responsable y se transfiere después |
| Jetson Orin en una fase 2 | Pendiente de decidir; diseño en §10 |
