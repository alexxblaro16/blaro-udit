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

### Tarde del 12/12 · instalación automática y medidas frente a Kali

- **Instalador de texto** (`blaro-instalar-texto`): hace falta para la variante robot (sin escritorio no hay Calamares) y para probar sin tocar nada a mano. Se escribió `tools/probar-instalacion.ps1`: arranca la ISO, entra en la consola por teclado virtual, instala, arranca desde el disco y ejecuta `blaro-pruebas`, que lo vuelca todo al puerto serie (un fichero de Windows).
- **Fallo: el instalador colgaba la sesión en vivo** al quitar casper. El chroot compartía `/run` con la sesión en vivo y el script de casper ejecutaba `systemctl daemon-reload` sobre el systemd de fuera. Arreglo: `/run` propio (tmpfs).
- **Fallo: la VM se congelaba** con mucho disco. No era la distro: VirtualBox va en modo NEM sobre Hyper-V (WSL2 lo activa). Con caché de disco del anfitrión y reloj KVM pasó a la primera.
- **Primera medida (aula, UEFI):** 49,7-51 s de arranque (objetivo < 45 s), 502-522 MB de RAM, 7,0 GB de disco. Kali en la misma VM: 28,1 s, 476 MB y 16,4 GB. Initramfs con zstd y `MODULES=dep`: el núcleo pasa de 19,6 a 15,7 s, pero el espacio de usuario varía mucho en la VM.
- **Variante robot:** 15,8 s, 5,2 GB, 9/9 herramientas, pero 438 MB de RAM (objetivo < 400). Investigado: los procesos solo sumaban 200 MB; el resto era la reserva del núcleo que sube sola con las páginas grandes transparentes (`vm.min_free_kbytes` = 66 MB). Fijada a 16 MB y quitados dos servicios que sobran en reposo (`lttng-sessiond`, `filter-chain`): 393 → 224 MB en caliente.

### Noche del 12/12 · logo nuevo

- Alejandro pidió un logo propio (diseño de Blaro Studio): engranaje amarillo con la U de UDIT convertida en cara de robot. Se probaron varias versiones (`artwork/logo/descartados`). La identidad de arranque entera pasa a negro y amarillo.
- **Fallo:** la barra de la opción elegida de GRUB seguía sin verse. ImageMagick guardaba sus piezas como PNG de paleta y GRUB solo lee color real (`PNG24:`/`PNG32:`).

### Madrugada del 13/12 · dos fallos del instalador en la variante robot

- `dpkg-query` acaba con error si le preguntas por un paquete que no existe (la variante robot no lleva Calamares); con `pipefail` paraba la instalación en el paso 5.
- Quitar casper disparaba la regeneración del initramfs **dentro** de la purga y se quedaba colgada 10 min. Como el paso 6 lo regenera igual, se desactiva durante la purga.
- La prueba completa no se pudo terminar: VirtualBox se quedaba sin CPU del anfitrión de madrugada (el reloj de la VM se paraba). No era un fallo del sistema.

## Domingo 13/12/2026 · Cierre de la fase 2

- **Prueba robot completa** relanzada con el PC en uso normal.
- **Arranque del aula:** en la VM, `console-setup` (13,9 s) y `keyboard-setup` (7,1 s) compilaban el mapa de teclado con `ckbcomp` (perl) en cada arranque, y con 2 núcleos eso retrasa a todos los demás (NetworkManager tardaba 13 s en el aula y 3 s en el robot). Arreglo: `setupcon --force --save-only` al construir y al instalar deja el mapa compilado en `/etc/console-setup/cached_*`.
- **Persistencia con Ventoy sin pincho real:** `tools/probar-ventoy.sh` hace en un fichero de disco lo mismo que el manual hace en el pincho (Ventoy 1.1.18 oficial con su SHA256, GPT, ISO en `/iso`, `casper-rw` en `/persistence`, `ventoy.json`); `tools/probar-ventoy.ps1` lo arranca en VirtualBox como disco USB, escribe en el directorio personal y en `/etc`, reinicia y comprueba que sigue ahí. Problemas al montarlo: el núcleo de WSL no trae exFAT (se monta con FUSE) y Ventoy2Disk necesita `parted`.

### Tarde del 13/12 · versión 0.2.0: cuatro fallos que solo salen probando de verdad

- **CI en rojo desde el 12/12.** Dos causas: los scripts perdieron el permiso de ejecución al subirlos desde Windows (`git update-index --chmod=+x`), y en un clon nuevo `udit-branding` no se construía porque git no guarda carpetas vacías. Se reprodujo la CI en WSL con un `git clone` limpio antes de subir el arreglo. Si falta el secreto con la clave del repositorio APT, la CI ahora avisa en vez de fallar.
- **La prueba robot se colgó en `update-grub`** (paso 6 del instalador), con la CPU de la VM parada: os-prober esperando a algún `grub-mount`. El instalador de texto ya no busca otros sistemas y tiene tiempo máximo. Con ese arreglo, la instalación robot pasó a la primera.
- **`setupcon` y la variable `VARIANT`.** La caché del teclado rompió la construcción: `setupcon` usa una variable `VARIANT` propia y buscaba `/etc/default/keyboard.robot`. Se ejecuta con `env -u VARIANT`. Lección: en scripts de construcción, nombres de variable propios (`BLARO_…`) habrían evitado el choque.
- **Seguridad: claves SSH compartidas.** En el registro de la construcción salían las huellas de las claves del servidor SSH generadas *al construir*: todas las instalaciones tendrían las mismas. Ahora la ISO no las lleva y cada equipo crea las suyas (servicio `blaro-claves-ssh` y el instalador). Es un fallo que ninguna prueba funcional habría detectado: lo encontró leer el registro.
- **El cable de red no funcionaba.** Diagnosticando por qué NetworkManager tardaba 10 s, su registro mostró la tarjeta Ethernet como «unmanaged»: el robot instalado no tenía IP ni SSH por cable. Ubuntu solo se la cede a NetworkManager si netplan lo dice, y no había ningún fichero de netplan. Arreglado y añadido a `blaro-pruebas`.
- **Arranque.** Medidos tres arranques del robot instalado: 42-43 s, cuando el 12/12 dio 15,8 s. Todo va 2-3 veces más lento hoy en la VM, también el núcleo, y VirtualBox está en modo NEM (sin VT-x directo, porque Hyper-V está activo): la medida en la VM no es fiable para el objetivo de 30 s, que hay que medir en el mini PC. Aun así se quitó del camino crítico lo que sobraba: el inicio de sesión ya no espera a NetworkManager (ADR-0009). Se descartaron con medidas quitar el complemento `ifupdown` (no cambia nada) y pasar a systemd-networkd (rompería la Wi-Fi del aula y los manuales).
- **Herramientas nuevas:** `tools/medir-arranque.ps1` (varios arranques seguidos, y con `-Orden` sirve para diagnosticar dentro de la VM sin tocarla a mano), `tools/construir-en-wsl.sh`, `tools/probar-ventoy.sh/.ps1`.

## Noche del 13/12 · versión 0.2.0 cerrada

- La prueba definitiva del aula se paraba en el paso 6. Al leer el registro del instalador desde la propia VM salió que **os-prober se seguía ejecutando**: `grub-mkconfig` pone `GRUB_DISABLE_OS_PROBER="auto"` antes de leer la configuración, así que pasarla como variable de entorno no hace nada. Va en `/etc/default/grub.d/`. La instalación baja de 14 min a 2,5 min.
- La VM sin ventana se congelaba (524 s sin latido) con el PC sin usar: Windows le quitaba la CPU. Con `-Ventana` las medidas son estables y mucho más rápidas.
- Con todo junto: aula 6-7 s y robot 6-7 s de arranque, RAM 320 y 215 MB, 10/10 y 12/12. **Todos los objetivos del enunciado se cumplen.** Etiqueta v0.2.0.
- Pendiente: Kali con la VM en ventana para comparar igual, persistencia en Ventoy con la ISO 0.2.0, prueba BIOS y el mini PC real.

## Lunes 14/12/2026 · Fase 3: perfil Robot (0.3.0)

- El robot instalado ya pasaba `blaro-robot-check` (ROS 2, talker/listener), pero la parte del Arduino no se había probado nunca: no hay placa en el PC de pruebas y el PING solo se mostraba, sin contar como acierto o fallo.
- **Arduino simulado:** VirtualBox expone el segundo puerto serie de la VM como servidor TCP y `tools/arduino-falso.py` responde como el sketch. Dentro del robot es `/dev/ttyS1`, así que `blaro-robot-check` admite ahora `--puerto`.
- **Dos fallos de la prueba, no del sistema:** PowerShell 5.1 partía la ruta del simulador por el espacio de «AÑO 2» (no arrancaba y parecía que el robot no respondía), y el firmware UEFI de VirtualBox ensucia los puertos serie con borrados de pantalla que se pegaban al `PING`. Lección: antes de culpar al sistema, mirar si el otro extremo de la prueba está vivo (el registro del simulador ni existía).
- **Resultado:** 14 bien, 0 fallos; `PONG 89933`; ROS 2 a los 135 s de encender (< 5 min). El sketch real compila con el `arduino-cli` de la ISO.
- Pendiente para la prueba real: Arduino por USB (`/dev/ttyACM*`, enlace `/dev/arduino/<serie>`, subir el sketch).

## Lunes 14/12/2026 (mediodía) · Fase 4: repositorio APT y perfiles (0.4.0 y 0.4.1)

- **Fallo gordo: el robot no resolvía nombres.** Al preparar `apt update` salió que no existía `/etc/resolv.conf`: la construcción lo enlaza a `systemd-resolved`, pero ese paquete nunca se instalaba. Afectaba a todas las ISO desde la 0.1.0 y ninguna prueba lo vio porque ninguna salía a Internet. Lección: una prueba de «tiene red» no basta; hay que resolver un nombre.
- **Repositorio publicado** desde el PC (`tools/publicar-apt.sh`) en GitHub Pages, firmado con la clave de Blaro-UDIT; la CI sigue sin el secreto.
- **Redes instalado desde el repositorio** en el robot; nmap y tshark funcionan.
- **Actualización:** publicada la 0.4.1 (un arreglo real de `blaro-robot-check`) y recibida con `apt upgrade`.
- **Seguridad y Aula «no instalables».** Engañoso: el índice de `universe` medía justo 60 MiB. Mis pruebas apagan la VM en caliente y cortaban el índice que el sistema acababa de bajar. Comprobado dos veces (antes 62.914.560 bytes, después 73.379.142). Con `sync` antes de apagar, Seguridad (353 paquetes) y Aula (531) se resuelven sin errores.

