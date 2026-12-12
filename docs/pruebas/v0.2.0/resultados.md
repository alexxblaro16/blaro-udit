# Pruebas de la versión 0.2.0 (en preparación)

Fecha: 12/12/2026. ISO `blaro-udit-0.1.0-aula-amd64.iso` (todavía con el número 0.1.0; SHA256 `24ee8389…`), construida a las 15:34 con todos los cambios de «Sin publicar» del CHANGELOG.

## Instalación completa en VirtualBox (UEFI, variante aula)

Máquina virtual: VirtualBox 7.2.20, 2 CPU, 4096 MB de RAM, disco vacío de 40 GB, firmware EFI.
Script: `tools\probar-instalacion.ps1 -Iso out\blaro-udit-0.1.0-aula-amd64.iso`.

| Paso | Resultado |
|---|---|
| Arranque de la ISO hasta el inicio de sesión en vivo | ~252-262 s (VirtualBox, CD virtual) |
| `blaro-instalar-texto --modo aula` | **Instalado en 7 min 25 s**, `FIN-INSTALACION 0` |
| Primer arranque desde el disco hasta LightDM | ~91 s medidos desde fuera (incluye firmware y GRUB) |
| `systemd-analyze` del sistema instalado | 19,6 s (núcleo) + 30,1 s (espacio de usuario) = **49,7 s** |
| Servicios con fallos | ninguno |
| ROS 2 talker/listener | 6 mensajes recibidos |

Capturas: `01-lightdm-instalado.png` (inicio de sesión del sistema instalado) y `02-instalador-texto.png` (salida del instalador). Salida completa de `blaro-pruebas`: `serie-instalada-efi-aula.txt`.

### Métricas frente a los objetivos del enunciado (perfil aula)

| Métrica | Medido | Objetivo | |
|---|---|---|---|
| RAM en reposo | 522 MB | < 900 MB | cumple |
| Disco usado | 7,0 GB | < 12 GB | cumple |
| Arranque (`systemd-analyze`) | 49,7 s | < 45 s | **no cumple** (por 4,7 s) |
| ISO | 1,8 GB | < 4 GB | cumple |

Lo que más pesa en el arranque: `console-setup` 11,9 s, `NetworkManager` 10,0 s (está en la cadena crítica hasta `network.target`), `keyboard-setup` 6,4 s y el núcleo 19,6 s. En VirtualBox sin aceleración de disco; falta medir en el mini PC.

### Fallos encontrados y arreglados

1. **El instalador de texto colgaba la sesión en vivo en el paso 5.** Montaba el `/run` de la sesión en vivo dentro del disco nuevo; al quitar `casper`, su script ejecuta `systemctl daemon-reload` si existe `/run/systemd/system`, y recargaba el systemd de la sesión en vivo. Arreglo: `/run` propio (tmpfs). Además, la salida de apt e initramfs se ve, queda en `/var/log/blaro-instalar-texto.log` y tiene un tiempo máximo.
2. **Logos de Ubuntu** en `/usr/share/pixmaps` (de `base-files`) y en el tema Papirus. Arreglo: se borran al construir y `udit-branding` instala `/etc/dpkg/dpkg.cfg.d/blaro-sin-logos-ubuntu` para que dpkg no los vuelva a poner al actualizar.
3. **Prueba de XFCE**: `xfce4-session --version` necesita pantalla gráfica y siempre fallaba desde la consola. Ahora se comprueba que el programa existe.
4. **initramfs con gzip** porque faltaba `zstd`: añadido a `udit-base`.
5. **Script de prueba**: una variable pisaba el nombre de la VM; tecleaba antes de que acabara el arranque; en el sistema instalado (teclado español) los símbolos salían cambiados.

Los arreglos 2 a 4 entran en la siguiente ISO; queda repetir la prueba con ella.

## Segunda ISO (17:34): initramfs con zstd y `MODULES=dep`

Prueba automática completa, sin tocar nada a mano (`serie-instalada-efi-aula-zstd.txt`):

| | Antes (gzip) | Con zstd y `MODULES=dep` |
|---|---|---|
| Núcleo + initramfs | 19,6 s | **15,7 s** |
| Espacio de usuario (primer arranque) | 30,1 s | 35,1 s |
| Total primer arranque | 49,7 s | 50,8 s |
| RAM en reposo | 522 MB | 508 MB |
| Disco | 7,0 GB | 6,95 GB |
| Herramientas | 19 de 20 (fallo de la prueba de XFCE) | **20 de 20** |
| `blaro-robot-check` | 10 bien | 10 bien |

El núcleo arranca 4 s antes. El espacio de usuario varía de una medida a otra en la VM (console-setup 13,9 s, NetworkManager 13,0 s, el disco aparece a los 9,8 s): hay que medir el segundo arranque y en el mini PC para sacar conclusiones.

Queda un logo de Ubuntu: `/usr/share/plymouth/ubuntu-logo.png` (de Plymouth). Añadido al borrado y a `blaro-sin-logos-ubuntu`.

### La VM se congelaba (no era la distro)

Tres intentos se congelaron en el paso 5 (dpkg leyendo su base de datos) con memoria de sobra. VirtualBox va en modo NEM sobre Hyper-V (lo tienen activo WSL2 y Docker): `HM: Attempting fall back to NEM: VT-x is not available` en `VBox.log`, y avisos `soft lockup` en la VM. Con la caché de disco del anfitrión (`--hostiocache on`) y el reloj paravirtualizado KVM (`--paravirtprovider kvm`) en `tools/probar-vm.ps1`, la prueba completa pasó a la primera.

## Variante robot (ISO de las 20:16, UEFI, `--modo robot`)

Prueba automática completa con `tools/probar-instalacion.ps1 -Modo robot`, en la misma VM (4 GB, hostiocache + KVM).

| | Resultado | Objetivo |
|---|---|---|
| ISO | 1,4 GB (aula: 1,8 GB) | — |
| Sesión en vivo hasta el inicio de sesión | ~61 s | — |
| Instalación | ~3 min | — |
| Arranque (`systemd-analyze`, primer arranque) | 7,5 s núcleo + 8,3 s espacio de usuario = **15,8 s** | < 30 s ✔ |
| RAM en reposo | **438 MB** | < 400 MB ✘ |
| Disco usado | **5,2 GB** | < 6 GB ✔ |
| Herramientas | 9 de 9 | — |
| `blaro-robot-check` | 12 bien, 0 fallos | — |
| Sin marca de Ubuntu | sin fallos | — |

Fallo encontrado: `casper-md5check.service` fallaba en el sistema instalado porque casper seguía instalado. La variante robot no lleva Calamares ni `udit-instalador`, y sin las listas de apt un nombre de paquete desconocido hace fallar el `apt-get purge` entero. Arreglado: el instalador solo quita los paquetes que están instalados (pendiente de probar en una ISO nueva).

Salida completa: `serie-instalada-efi-robot.txt`.
