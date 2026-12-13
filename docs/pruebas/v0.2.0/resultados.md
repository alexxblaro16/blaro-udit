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

### RAM del perfil robot: de dónde salía y cómo se bajó

Medido en la VM robot instalada (4 GB), en reposo tras entrar por consola:

- `free -m` daba **392-393 MB usados**, pero los procesos solo sumaban unos 200 MB (lo que más gasta: NetworkManager 19 MB, wireplumber 17 MB, journald 16 MB, systemd 13 MB, pipewire 12 MB, lttng-sessiond 11 MB).
- El resto era **reserva del núcleo**: con las páginas grandes transparentes (THP) activas, el núcleo sube él solo `vm.min_free_kbytes` a 67.584 kB (66 MB), y con sus márgenes («watermarks») aparta unos 110 MB. Las versiones nuevas de `free` calculan «usado» como total menos disponible, así que esa reserva cuenta como ocupada aunque nadie la use.
- Dos servicios sobraban en reposo: `lttng-sessiond` (lo arrastra `ros-jazzy-tracetools`; el comando `lttng` lo arranca solo cuando hace falta trazar) y `filter-chain` de PipeWire (dispositivos de audio virtuales).

Cambios en `udit-robot` (commit `5e2b7e9`):

- `/usr/lib/sysctl.d/60-blaro-robot.conf`: `vm.min_free_kbytes = 16384` (16 MB; sin THP el núcleo pondría unos 8 MB para 4 GB).
- `postinst`: desactiva `lttng-sessiond.service` y, para todos los usuarios, `filter-chain.service`.

Probado en caliente en la misma VM: **393 MB → 224 MB** usados (`free -m`), objetivo < 400 MB. Falta comprobarlo con una instalación nueva desde la ISO.

### Arranque con el logo nuevo (ISO de aula de las 21:4x)

- `03-grub-logo-nuevo.png`: menú de GRUB en negro y amarillo. Se arregló un fallo que venía de antes: la barra de la opción elegida no se dibujaba porque ImageMagick guardaba sus piezas como PNG de paleta y GRUB solo lee PNG de color real (ahora `PNG24:`/`PNG32:` en `artwork/generate.sh`).
- `04-plymouth-logo-nuevo.png`: pantalla de carga con los puntos en amarillo y el engranaje abajo.
- `05-escritorio-logo-nuevo.png`: escritorio de la sesión en vivo.

## 13/12 · Prueba robot con los arreglos del instalador (ISO de las 02:18)

Prueba automática relanzada a las 12:05 con el PC en uso normal (`out\probar-instalacion-robot.log`).

| Paso | Resultado |
|---|---|
| Sesión en vivo hasta la consola | ~226 s |
| 1-5 del instalador (particiones, copia, fstab, usuario, quitar casper) | bien; casper se quita sin colgarse (arreglo de la madrugada comprobado) |
| 6: initramfs y `grub-install` (dos veces, normal y ruta de respaldo) | bien, «Installation finished. No error reported.» |
| 6: `update-grub` | **se quedó bloqueado más de 15 min** |

Diagnóstico: la CPU de la VM estaba parada (registros a cero en el depurador de VirtualBox), así que no era un bucle, sino un proceso esperando. Lo único que hace `update-grub` que puede esperar indefinidamente es **os-prober**, que monta cada partición que encuentra (también el CD en vivo) con `grub-mount` (FUSE) para buscar otros sistemas. La VM tampoco respondía al teclado, así que no se pudo confirmar con `ps`: es la causa más probable, no la comprobada.

Arreglo (commit `4c7d608`): el instalador de texto ejecuta `update-grub` con `GRUB_DISABLE_OS_PROBER=true` (el equipo solo lleva Blaro-UDIT; el arranque doble queda para Calamares en la variante aula) y con un tiempo máximo de 5 minutos: si no acaba, la instalación falla con un mensaje en vez de quedarse colgada.

También se vio que el script de prueba tecleaba antes de que la consola terminara de cambiar a la distribución de EE. UU. (el «vigilante» salió con los símbolos cambiados): ahora espera 25 s tras entrar y 8 s tras `loadkeys`.

## 13/12 · ISO robot 0.2.0 (17:20): instalación completa y tres arranques

Prueba automática completa con `tools/probar-instalacion.ps1 -Modo robot` (`out\probar-instalacion-robot-0.2.0.log`): **instalación correcta** (el arreglo de `update-grub` funciona), 12 de 12 en `blaro-robot-check`, 9 de 9 herramientas, sin marca de Ubuntu, clave SSH propia del equipo.

Después, `tools/medir-arranque.ps1 -Veces 3` (arranques 2.º a 4.º del sistema instalado):

| Arranque | Núcleo | Espacio de usuario | Total | RAM en reposo |
|---|---|---|---|---|
| 1 | 18,6 s | 23,9 s | 42,5 s | 212 MB |
| 2 | 15,4 s | 26,8 s | 42,2 s | 213 MB |
| 3 | 16,6 s | 26,2 s | 42,8 s | 212 MB |

- **RAM: 212 MB** (objetivo < 400 MB): cumple con margen; el ajuste de la reserva del núcleo funciona en una instalación nueva.
- **Disco: 5,1 GB** (objetivo < 6 GB): cumple.
- **Arranque: ~42,5 s** (objetivo < 30 s): **no cumple**. El 12/12 la misma variante dio 15,8 s. Hoy todo va unas 2-3 veces más lento en la VM, también el núcleo (7,5 s → 15-18 s), que no ha cambiado, así que buena parte es la propia VM (VirtualBox sobre Hyper-V). Lo que más pesa dentro del sistema es NetworkManager (9-10 s, en la cadena crítica).
- `keyboard-setup` baja de 7,1 a 3 s y `console-setup` desaparece de la lista: la caché de `setupcon` funciona.

### NetworkManager: diagnóstico y un fallo grave que no se veía

Con `tools/medir-arranque.ps1 -Orden …` se sacó su registro: tras cargar los complementos de configuración se queda parado 6,6 s en el arranque (2,1-3,2 s reiniciándolo con el sistema en reposo). Quitar el complemento `ifupdown` no cambia nada (descartado). Pero el mismo registro mostró que **la tarjeta de cable estaba «unmanaged»**: NetworkManager no la gestionaba, el robot no tenía IP por Ethernet y no se habría podido entrar por SSH. Ubuntu solo deja el cable a NetworkManager si netplan se lo encarga, y Blaro-UDIT no traía ningún fichero de netplan. Arreglado en `udit-base` (`/etc/netplan/01-blaro-udit-network-manager.yaml`); probado en la VM: el cable pasa a «connected» con IP. `blaro-pruebas` lo comprueba desde ahora.

## 13/12 · ISO aula 0.2.0 (18:51): instalación completa y tres arranques

Con todos los arreglos del día (claves SSH propias, netplan, caché del teclado, ADR-0009 primera parte). Prueba automática completa y `medir-arranque.ps1 -Veces 3`. Series en `series/aula-0.2.0-*.txt`.

| | Resultado | Objetivo (aula) |
|---|---|---|
| Instalación (`blaro-instalar-texto --modo aula`) | correcta, 13 min 54 s (el 12/12: 7 min 25 s; la VM va más lenta hoy) | — |
| `blaro-robot-check` | 10 bien, 0 fallos | — |
| Herramientas del aula | Firefox, VSCodium, XFCE, y las de redes y robot: bien | — |
| Red por cable | gestionada por NetworkManager, con IP | — |
| RAM en reposo (tres arranques) | **311-323 MB** | < 900 MB ✔ |
| Disco | **6,95 GB** | < 12 GB ✔ |
| Arranque (tres arranques) | 46,3 · 45,6 · 45,9 s | < 45 s ✘ (por menos de 1 s) |

Cadena crítica del tercer arranque: `graphical.target → multi-user.target → ssh.service → network.target → NetworkManager (+13,6 s)`. El inicio de sesión ya no esperaba a la red (ADR-0009), pero **el servidor SSH sí**. Arreglo: SSH activado por socket (segunda parte del ADR-0009), que entra en la siguiente ISO.

Detector de escritorio de los scripts de prueba: con el fondo nuevo (logo amarillo sobre negro) la captura pesaba 144 KB y el umbral antiguo era 150 KB; ahora se reconoce cuando la pantalla deja de cambiar.

### Robot 0.2.0 con la red arreglada (ISO de las 18:14)

Instalación correcta; cable «connected» con IP; 12 de 12; RAM 215-218 MB; disco 5,1 GB; arranques 43,6 · 43,5 · 42,2 s (NetworkManager 9,6 s en la cadena crítica). Series de los tres arranques en `series/robot-0.2.0-red-arranque-*.txt` (la de la instalación se sobrescribió al relanzar la prueba; sus cifras se anotaron antes).

### La VM se congela con el PC sin usar (13/12, 20:20)

En la prueba definitiva del aula (ISO de las 19:58) el instalador iba por el paso 6 y la VM dejó de recibir CPU: `VBox.log` registra «Guest seems to be unresponsive. Last heartbeat received 524 seconds ago» y un retraso de reloj de 383 s. No hubo suspensión del PC (sin eventos de energía, enchufado). Coincide con lo de la madrugada: con el PC sin usar, Windows da muy poca CPU a los procesos de fondo sin ventana, y la VM sin ventana (`--type headless`) lo es. La prueba se cortó por tiempo (25 min) sin fallo del sistema.

Cambio en las herramientas: `probar-instalacion.ps1` y `medir-arranque.ps1` aceptan `-Ventana` (VM en una ventana visible de VirtualBox), y la espera de la instalación sube a 40 min.

### El arreglo de os-prober de la mañana no funcionaba (13/12, 20:50)

La prueba definitiva del aula (con ventana) acabó en `FIN-INSTALACION 1`: «update-grub ha fallado o no ha acabado en 5 min». El registro del instalador, leído desde la propia VM, decía «Warning: os-prober will be executed…» y después «Terminated»: os-prober se ejecutaba aunque se le pasaba `GRUB_DISABLE_OS_PROBER=true`. En `/usr/sbin/grub-mkconfig` (línea 144) la variable se fija a `"auto"` antes de leer `/etc/default/grub` y `/etc/default/grub.d/`, así que la que viene del entorno se pierde. La instalación robot de la tarde pasó solo porque esa vez os-prober no se colgó.

Arreglo: `blaro-instalar-texto` escribe `GRUB_DISABLE_OS_PROBER=true` en `/etc/default/grub.d/89-blaro-sin-os-prober.cfg` del disco nuevo; en el robot se queda, en el aula se borra al terminar. Lección: comprobar en el registro que un arreglo hace efecto, no solo que el síntoma desaparece una vez.

También se subió de 40 a 90 s el mínimo para dar por bueno el escritorio en las pruebas: el menú de GRUB también es una pantalla gráfica quieta de más de 100 KB y se tomaba por el escritorio.

## 13/12 · Prueba definitiva de la versión 0.2.0 (ISOs de las 21:02 y 21:10)

ISOs con todos los arreglos (incluido os-prober en `grub.d`). VM en ventana (`-Ventana`). Series en `series/definitiva-*.txt`.

| | Aula | Robot |
|---|---|---|
| Sesión en vivo lista | ~71 s | ~30 s |
| Instalación | **2 min 30 s**, correcta | **2 min**, correcta |
| `blaro-robot-check` | 10 bien, 0 fallos | 12 bien, 0 fallos |
| NetworkManager gestiona el cable | sí | sí |
| SSH escuchando (ssh.socket) | sí | sí |
| Arranque, 1.ª vez tras instalar | 7,2 s | 4,3 s |
| Arranques medidos | 5,8 · 6,7 · 7,3 s | 7,1 · 6,8 · 5,6 s |
| RAM en reposo | 319-337 MB (397 en el primero) | 212-221 MB (262 en el primero) |
| Disco | 6,95 GB | 5,1 GB |

Cadena crítica del robot: `multi-user.target @1,8 s ← NetworkManager +0,8 s`. Del aula: `graphical.target @2,1 s ← multi-user.target ← NetworkManager +1,0 s`. Ni el inicio de sesión ni SSH esperan ya a la red.

**Las dos variantes cumplen todos los objetivos.** Ojo al comparar con las medidas anteriores del mismo día (42-46 s): aquellas se hicieron sin ventana y la VM iba con poca CPU; la de Kali (28,1 s, 12/12) también, así que falta repetirla igual para compararlas en igualdad.

## 13/12 · USB con Ventoy y persistencia (ISO aula 0.2.0)

Pincho virtual de 8 GB hecho con `tools/probar-ventoy.sh` (Ventoy 1.1.18 de verdad, la ISO y un fichero de persistencia de 2 GB), arrancado en VirtualBox con EFI. Serie en `series/ventoy-persistencia.txt`.

1. **Primer arranque** (menú de Ventoy → ISO → «…guardando los cambios»): sesión en vivo con `/` en overlay sobre `/cow` (la persistencia). Se escribe `prueba-1797197404` en `~/persistencia.txt` y en `/etc/blaro-persistencia`.
2. **Apagado y encendido en frío.**
3. **Segundo arranque:** al elegir la ISO, Ventoy enseña un submenú (captura `capturas/ventoy-submenu-segundo-arranque.png`). En **«Boot in normal mode»** falla con `error: cannot load image` (también con `sudo reboot`). En **«Boot in grub2 mode»** arranca, y con la entrada «…guardando los cambios» lee:

```
BOOT_IMAGE=/casper/vmlinuz boot=casper persistent quiet splash ... rdinit=/vtoy/vtoy ---
leido: prueba-1797197404
sistema: prueba-1797197404
```

**Resultado: la persistencia funciona** (lo guardado en el directorio personal y en el sistema sobrevive al apagado). Detalles que no son de Blaro-UDIT:

- El firmware EFI de VirtualBox no arranca desde su almacenamiento USB emulado: el pincho virtual se conecta como disco SATA (el contenido es el mismo).
- El fallo de «normal mode» en el segundo arranque solo se ha visto en VirtualBox; falta probarlo en un pincho real. Si también pasa ahí, el manual dirá que se use «Boot in grub2 mode» (o se fija con `"VTOY_DEFAULT_IMAGE"`/modo grub2 en `ventoy.json`).
- El segundo arranque se hizo a mano en la VM (la prueba automática aún no elige el modo grub2).
