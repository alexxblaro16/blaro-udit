# Uso por perfil

Lista y gestión: `blaro-perfil` · Chuleta: `blaro-ayuda` · Guías en el menú «Guías de las asignaturas».

## Robot (`udit-robot`)

| Tarea | Orden |
|---|---|
| Comprobar todo | `blaro-robot-check` (con un Arduino con el sketch `tests/arduino/eco_blaro`: `blaro-robot-check --serie`) |
| ROS 2: prueba de comunicación | `ros2 run demo_nodes_cpp talker` y en otra terminal `ros2 run demo_nodes_py listener` |
| Espacio de trabajo | `mkdir -p ~/ros2_ws/src && cd ~/ros2_ws && colcon build` |
| Dependencias de un paquete | `rosdep update && rosdep install --from-paths src -y --ignore-src` |
| Arduinos conectados | `arduino-cli board list` · `ls /dev/arduino/` |
| Probar un puerto concreto | `blaro-robot-check --serie --puerto /dev/ttyS1` (por ejemplo, el Arduino simulado de `tools/probar-robot.ps1` en una VM) |
| Subir un programa | `arduino-cli compile --fqbn arduino:avr:uno CARPETA && arduino-cli upload -p /dev/ttyACM0 --fqbn arduino:avr:uno CARPETA` |
| Voz e IA | `sudo blaro-ia instalar` · `blaro-ia decir "hola"` · `blaro-ia escuchar 5` · `blaro-ia preguntar "..."` |

ROS 2 se carga solo en cada terminal (`/etc/profile.d/blaro-udit.sh`). Para que varios robots del aula no se mezclen, usa un `ROS_DOMAIN_ID` distinto en cada uno (`export ROS_DOMAIN_ID=7`).

## Redes (`udit-redes`)

Wireshark (sin ser administrador si estás en el grupo `wireshark`), `tshark`, `nmap`, `tcpdump`, `iperf3`, `mtr`, `traceroute`, `dig`, `nslookup`, `arp-scan`. Ejemplos en las guías.

## Seguridad (`udit-seguridad`)

Se instala con `blaro-perfil instalar seguridad` (no va dentro de la ISO por tamaño).

- **Defensa:** `ufw`, `nft`, `suricata`, `lynis audit system`, `fail2ban-client`, OpenVAS (`sudo gvm-setup` la primera vez: descarga la base de vulnerabilidades, tarda), `ssh`.
- **Hacking ético (solo laboratorio):** `msfconsole`, `burpsuite`, `zaproxy`, `john`, `hydra`, `aircrack-ng`. La primera vez aparece el aviso de uso exclusivo en el laboratorio y hay que escribir ACEPTO.
- **Forense:** `autopsy`, `fls`/`mmls` (The Sleuth Kit), Python con pandas.

## Aula (`udit-aula`)

Escritorio XFCE, Firefox, VSCodium (extensiones de ROS y Python desde Open VSX), editor, visor de imágenes, terminal de ROS 2 en el menú y las guías de las asignaturas.
