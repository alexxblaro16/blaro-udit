# Guion de la demostración (unos 10 minutos)

Lo que se enseña y en qué orden, con lo que debe salir en cada paso. Todo está comprobado en la VM de referencia (ver `docs/pruebas/`). Si algo falla en directo, cada paso tiene su plan B.

## Antes de empezar (preparación, 15 min antes)

- [ ] Portátil enchufado y con la VirtualBox abierta. VMs: `Blaro-UDIT-instalada-efi-aula`, `Blaro-UDIT-instalada-efi-robot` y `kali-linux-2026.3-virtualbox-amd64`, todas apagadas.
- [ ] Pincho con Ventoy, la ISO aula y la carpeta `persistence` (por si se arranca en el equipo del aula).
- [ ] Una terminal de PowerShell en la carpeta del repositorio.
- [ ] Abiertos en el navegador: la release (`github.com/alexxblaro16/blaro-udit/releases`), el repositorio APT (`alexxblaro16.github.io/blaro-udit/apt`) y `docs/pruebas/informe.md`.
- [ ] Usuario de las VMs: `alumno` / `udit2026`.

## 1. Qué es y por qué (1 min)

Una distribución propia sobre Ubuntu 24.04 + ROS 2 Jazzy para el cerebro del robot UDITO y para las asignaturas de Sistemas Operativos, Redes y Seguridad. Dos variantes, **aula** (escritorio) y **robot** (sin escritorio), construidas con un script, sin pasos a mano, y con su propio repositorio APT.

## 2. El arranque con identidad propia (2 min)

Encender la VM aula (con ventana).

| Qué se ve | Requisito |
|---|---|
| Menú de GRUB con el logo de Blaro-UDIT, en negro y amarillo | Identidad en GRUB |
| Animación de Plymouth con el logo | Identidad en el arranque |
| Inicio de sesión de LightDM con el fondo propio | Identidad en el inicio de sesión |

En una terminal: `cat /etc/os-release` y `lsb_release -a` → dicen **Blaro-UDIT**, en ningún sitio **Ubuntu**.
**Plan B:** las capturas de `docs/pruebas/v0.2.0/` (GRUB, Plymouth y escritorio).

## 3. El robot y ROS 2 (2 min)

Encender la VM robot. Entrar como `alumno` y ejecutar:

```bash
blaro-robot-check
```

Debe salir: ROS 2 Jazzy, **talker (C++) y listener (Python) se comunican**, colcon, rosdep, arduino-cli, pyserial, audio, espeak-ng, llama.cpp y OpenCV, y al final `Resultado: 12 bien, 0 fallos`.

Con un Arduino de verdad, con el sketch `tests/arduino/eco_blaro` cargado: `blaro-robot-check --serie` → `responde a PING: PONG <ms>`.
**Sin Arduino:** desde Windows, `tools\probar-robot.ps1 -Vm Blaro-UDIT-instalada-efi-robot -Ventana` enciende el robot con un Arduino simulado y da `14 bien, 0 fallos` en unos 2 min y medio.

## 4. Perfiles y actualizaciones desde el repositorio propio (2 min)

En la VM robot:

```bash
cat /etc/apt/sources.list.d/blaro-udit.sources   # el repositorio propio, firmado
sudo apt update                                  # descarga InRelease de alexxblaro16.github.io
apt policy udit-base                             # versión instalada y la del repositorio
sudo apt install udit-redes                      # perfil Redes: nmap, Wireshark, iperf3...
```

Contar que el 14/12 se publicó la 0.4.1 y el robot, que tenía la 0.4.0, la recibió con `sudo apt upgrade`.
**Plan B (sin Internet):** `docs/pruebas/v0.4.0/resultados.md`, con la salida de la instalación y de la actualización.

## 5. Las cifras frente a Kali (2 min)

Enseñar la tabla del apartado 5.5 del informe. Las tres medidas son de la **misma VM**, con el **mismo método**:

| | Blaro-UDIT aula | Blaro-UDIT robot | Kali 2026.3 |
|---|---|---|---|
| Arranque | 6-7 s | 5-7 s | 6,6-8,8 s |
| RAM en reposo | 305-337 MB | 214 MB | 486-507 MB |
| Disco | 7,0 GB | 5,1 GB | 16,4 GB |
| ROS 2 | sí | sí (operativo a los 135 s de encender) | no |

Si da tiempo: `free -m` y `df -h /` en la VM aula y en Kali, uno junto al otro.

## 6. Cómo se ha hecho y qué falló (1 min)

- Construcción por script (`build/build-iso.sh`) en WSL y en GitHub Actions, con versiones etiquetadas, CHANGELOG y release con las ISO.
- Pruebas automáticas en VirtualBox: el script instala, arranca, mide y lo vuelca todo al puerto serie, sin tocar nada a mano.
- Fallos que solo salieron probando de verdad: claves SSH compartidas entre equipos, cable de red sin gestionar, os-prober colgando la instalación y **ningún equipo resolvía nombres** (faltaba `systemd-resolved`, encontrado al publicar el repositorio APT). Todos están en `docs/diario.md`.

## Preguntas que pueden salir

- **¿Por qué Ubuntu 24.04 y no Debian o Kali?** Porque ROS 2 Jazzy solo tiene paquetes oficiales para Ubuntu 24.04, y tiene soporte hasta 2029 (ADR-0001).
- **¿Por qué no lleva las herramientas de Kali?** El aula y el robot no las necesitan siempre: van en el perfil Seguridad, instalable desde el repositorio. Por eso ocupa menos de la mitad de disco.
- **¿Y en el mini PC real?** La ISO usa el núcleo HWE para hardware reciente. Falta probarla en el mini PC, con un Arduino por USB y con un pincho real.
- **¿Cómo se firma el repositorio?** Con una clave Ed25519 propia. La parte pública va en `udit-base` y la privada no se sube nunca (`docs/manual/repositorio-apt.md`).
