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

## [1.0.1] - 2026-12-14

### Cambiado
- El logo de UDIT pasa a ser el **oficial** (`artwork/src/udit-oficial.png`, en blanco, envuelto en `udit.svg`) en el menú de GRUB, la animación de Plymouth, el fondo del escritorio e inicio de sesión y la portada de los PDF. Se elimina el rótulo provisional `udit-provisional.svg`.
- Plymouth centra en altura el logo de UDIT (apaisado) con el de ROBITA-LAB.
- Logo de ROBITA-LAB rehecho: cabeza de robot maciza con visor, ojos LED y sombra dura, «ROBITA» en blanco y «LAB» en una placa cian.

### Añadido
- **Meter el USB e instalar:** la primera opción del menú de arranque, la que se elige sola, es «Instalar Blaro-UDIT». Arranca la sesión en vivo y abre el instalador por sí mismo (parámetro `blaro.instalar` + `/etc/xdg/autostart/blaro-instalar.desktop`). «Probar» sigue disponible. La variante robot arranca por defecto en «Modo robot» (ahora por su identificador, no por su posición).

## [1.0.0] - 2026-12-14

> **Entrega.** Las seis fases del plan están hechas en la VM de referencia: requisitos y diseño,
> ISO con identidad propia, perfil Robot (ROS 2 + Arduino por serie), repositorio APT con
> actualizaciones, instalación en UEFI y BIOS y persistencia con Ventoy, e informe frente a Kali
> con guion de la demostración. Los paquetes y las ISO de la 1.0.0 solo cambian la versión
> respecto a los de la 0.4.x, que son los que se probaron.
>
> **Pendiente con hardware:** mini PC (NVMe, sin virtualización), Arduino por USB y pincho real
> con Ventoy.

### Añadido

- Guion de la demostración (`docs/demostracion.md` y entregable 08 en PDF).



### Comprobado

- Robot instalado en BIOS: 12/12, arranque 7,0 s.
- Aula 0.4.1: arranque 6,0-7,1 s y RAM 305-337 MB (el arreglo del DNS no cuesta nada).
- Kali medida en igualdad (VM en ventana): 6,6-8,8 s y 486-507 MB. El informe frente a Kali se ha actualizado (apartado 5.5).

## [0.4.1] - 2026-12-14

> Versión publicada para la prueba de actualización de la fase 4: un equipo con la 0.4.0 la recibe
> con `apt upgrade` desde el repositorio.

### Cambiado

- `blaro-robot-check` solo ejecuta `arduino-cli board list` si hay placas USB (sin ellas, `arduino-cli` intentaba descargar su índice y llenaba la salida de errores).

## [0.4.0] - 2026-12-14

> **Resultado:** fase 4 cerrada. Repositorio APT firmado y publicado en
> https://alexxblaro16.github.io/blaro-udit/apt. Desde el robot instalado: Redes se instala,
> Seguridad (353 paquetes) y Aula (531) se resuelven sin errores, y `apt upgrade` lleva de 0.4.0 a
> 0.4.1. Detalle en `docs/pruebas/v0.4.0/resultados.md`.

### Arreglado

- **DNS:** ningún equipo instalado resolvía nombres. `udit-base` depende de `systemd-resolved` y `libnss-resolve` (el enlace `/etc/resolv.conf` apuntaba a un fichero que nunca existía) y la construcción prepara ese fichero en el chroot. `blaro-pruebas` comprueba el DNS.
- Pruebas en VM: `sync` antes del apagado en caliente (cortaba a 60 MiB un índice de APT recién descargado).

### Añadido

- `tools/publicar-apt.sh`: firma y genera el repositorio desde el PC con la clave local (anillo temporal) en la rama `gh-pages`, mientras la CI no tenga el secreto.
- Rama `gh-pages` con GitHub Pages y `.gitattributes` sin conversión de finales de línea.

## [0.3.0] - 2026-12-14

> **Resultado:** fase 3 cerrada. `blaro-robot-check --serie` da 14 bien y 0 fallos en el robot
> instalado: ROS 2 Jazzy (talker C++ y listener Python), Arduino por puerto serie (simulado),
> audio, voz e IA local. ROS 2 comprobado a los 135 s de encender (RNF-05: < 5 min).
> Detalle en `docs/pruebas/v0.3.0/resultados.md`.

### Añadido

- `tools/arduino-falso.py`: Arduino simulado que responde como el sketch `eco_blaro`, conectado al segundo puerto serie de la VM por TCP.
- `tools/probar-robot.ps1`: enciende el robot instalado con el Arduino simulado, ejecuta `blaro-robot-check --serie --puerto /dev/ttyS1` y cronometra RNF-05.
- `blaro-robot-check --puerto DEV` para probar un puerto concreto (por ejemplo `/dev/ttyS1`).

### Cambiado

- `blaro-robot-check --serie` exige `PONG` como respuesta (antes solo lo mostraba) y falla si no hay ningún Arduino.

### Comprobado

- El sketch `tests/arduino/eco_blaro` compila con el `arduino-cli` 1.6.0 de la ISO para Arduino Uno (3.814 bytes, 11 %).

## [0.2.0] - 2026-12-13

> **Resultado:** las dos variantes cumplen todos los objetivos medibles del enunciado en la VM de
> referencia. Aula: arranque 5,8-7,3 s (< 45), RAM 319-337 MB (< 900), disco 6,95 GB (< 12).
> Robot: arranque 5,6-7,1 s (< 30), RAM 212-221 MB (< 400), disco 5,1 GB (< 6). Instalación en
> 2-2,5 min. Detalle en `docs/pruebas/v0.2.0/resultados.md` y `docs/pruebas/informe.md`.

### Comprobado (13/12, noche)

- **Persistencia en USB con Ventoy:** lo escrito en el primer arranque (directorio personal y `/etc`) sigue ahí tras apagar y encender. En VirtualBox el segundo arranque necesita «Boot in grub2 mode» en Ventoy (en «normal mode» da `cannot load image`); falta probarlo en un pincho real.

### Arreglado (13/12, noche)

- `update-grub` seguía lanzando os-prober: la variable de entorno no sirve porque `grub-mkconfig` la pisa. Ahora va en `/etc/default/grub.d/89-blaro-sin-os-prober.cfg` (para siempre en el robot, solo durante la instalación en el aula). La instalación pasó de 13-14 min a 2-2,5 min.
- Pruebas en VM: opción `-Ventana` (sin ventana la VM se quedaba sin CPU con el PC sin usar), espera de 40 min para la instalación, escritorio aceptado a partir de 90 s (el menú de GRUB se confundía con él) y `medir-arranque.ps1` espera a que la VM esté apagada antes de tocar su configuración.

### Arreglado (13/12, mañana)
- CI: los scripts habían perdido el permiso de ejecución al subirlos desde Windows («Permission denied» en todas las ejecuciones desde el 12/12); `udit-branding` no se construía en un clon nuevo porque git no guarda carpetas vacías. La CI vuelve a estar en verde.
- CI: sin el secreto `APT_GPG_PRIVATE_KEY` avisa y no publica el repositorio APT, en vez de fallar.
- `tests/estaticas.sh`: la comprobación de logos de Ubuntu contaba como fallo las líneas que precisamente los borran.
- Arranque: el mapa de teclado y la letra de la consola se dejan compilados (`setupcon --save-only`) al construir y al instalar; `console-setup` y `keyboard-setup` tardaban 13,9 s y 7,1 s en el perfil aula.

### Seguridad (13/12)
- **La ISO llevaba las claves SSH del servidor generadas al construirla**: todos los robots y equipos del aula instalados desde ella tenían las mismas, y cualquiera de ellos podía hacerse pasar por otro en la red del laboratorio. Ahora la construcción las borra, `blaro-claves-ssh.service` (en `udit-base`) crea unas propias en el primer arranque y `blaro-instalar-texto` las crea nuevas al instalar. `blaro-pruebas` enseña la huella y `tests/estaticas.sh` comprueba que la ISO no las lleve.
- **El cable de red no funcionaba en el sistema instalado**: NetworkManager dejaba la tarjeta Ethernet como «unmanaged» (Ubuntu solo se la da si netplan se lo encarga, y `/etc/netplan` estaba vacío), así que el robot no pedía IP y no se podía entrar por SSH. `udit-base` instala `/etc/netplan/01-blaro-udit-network-manager.yaml` (`renderer: NetworkManager`, modo 600) y `blaro-pruebas` comprueba que el cable esté gestionado. Probado en la VM: el cable pasa a «connected» con IP por DHCP.
- Instalador de texto: `update-grub` sin os-prober y con tiempo máximo de 5 min (se quedó bloqueado más de 15 min en la prueba robot). Primero se pasó `GRUB_DISABLE_OS_PROBER=true` como variable de entorno y **no servía**: `grub-mkconfig` la pisa con «auto» antes de leer la configuración (la instalación del aula de las 20:38 se cortó por eso). Ahora va en `/etc/default/grub.d/89-blaro-sin-os-prober.cfg`: para siempre en el robot y solo durante la instalación en el aula (para no perder el arranque doble).
- Construcción: `setupcon` se ejecuta sin la variable `VARIANT`, que toma como suya.

### Cambiado (13/12)
- El inicio de sesión (consola y LightDM) ya no espera a que NetworkManager configure la red (ADR-0009): `udit-base` genera una copia de `systemd-user-sessions.service` sin `network.target`, con un disparador de dpkg que la regenera al actualizar systemd. Prueba: `tests/sesiones-sin-red.sh`.
- SSH activado por socket (`ssh.socket`, lo que trae Ubuntu 24.04) en vez de `ssh.service`, que esperaba a la red y retrasaba todo `multi-user.target` (13,6 s de NetworkManager en la VM del aula). ADR-0009.

### Añadido (13/12)
- `tools/probar-ventoy.sh` y `tools/probar-ventoy.ps1`: prueba automática del USB con Ventoy y persistencia en un pincho virtual (Ventoy 1.1.18 oficial, VM con disco USB, escribe, reinicia y comprueba).
- `tools/vm-teclado.ps1 -Tecla abajo|arriba|esc`: flechas y Esc para los menús de Ventoy y GRUB.

### Arreglado (13/12, madrugada)
- `blaro-instalar-texto`: `dpkg-query` acaba con error si algún paquete no existe y, con `pipefail`, paraba la instalación en el paso 5.
- `blaro-instalar-texto`: quitar casper disparaba la regeneración del initramfs dentro de la purga y se quedaba colgada (10 min); ahora el disparador se desactiva durante la purga y el paso 6 lo regenera.
- `tools/probar-instalacion.ps1`: en modo robot espera a la consola de texto de verdad (ni la pantalla negra ni la de Plymouth) y no teclea antes del indicador.

### Añadido
- `blaro-instalar-texto`: instalador sin escritorio para la variante robot (particiones GPT para UEFI o BIOS, copia del sistema, usuario, `fstab`, swap y GRUB) y para las pruebas automáticas.
- `blaro-pruebas`: ejecuta todas las comprobaciones en el equipo (`systemd-analyze`, sin marca de Ubuntu, herramientas, robot y métricas) y puede volcarlas al puerto serie.
- `tools/probar-instalacion.ps1`: prueba completa en VirtualBox (arranca la ISO, instala, arranca desde el disco y ejecuta `blaro-pruebas`). `tools/vm-teclado.ps1` escribe en la VM; `probar-vm.ps1 -Serie` guarda el puerto serie.
- Opciones avanzadas en el menú de la ISO: diagnóstico (mensajes en pantalla y por el puerto serie) y arranque copiando el sistema a la RAM.
- Entregables en PDF desde la documentación (`make documentos`): requisitos y diseño, y manual.
- ADR-0008: instalador gráfico Calamares.
- Modo robot de `blaro-perfil`: además de arrancar sin escritorio, desactiva los servicios de escritorio.
- Logo nuevo de Blaro-UDIT, diseño de Blaro Studio: engranaje con la U de UDIT y cara de robot (`artwork/logo/`, con su historia de diseño). La identidad de arranque (GRUB, Plymouth, fondos, Calamares y guías) pasa a negro y amarillo.
- Variante robot de la ISO probada de punta a punta (instalación sin escritorio, 15,8 s de arranque y 5,2 GB de disco).
- Perfil robot: reserva de memoria del núcleo ajustada (`vm.min_free_kbytes` = 16 MB) y sin `lttng-sessiond` ni `filter-chain` en reposo; RAM en reposo de 393 a 224 MB en la VM.
- Initramfs con zstd y, en el equipo instalado, solo con los módulos de su hardware (`MODULES=dep`).
- `probar-instalacion.ps1 -Modo robot`: espera a la consola sin escritorio.

### Corregido
- Se veía la barra de la opción elegida en GRUB (faltaban piezas del estilo *pixmap*).
- La sesión en vivo no entraba sola en el escritorio (faltaba `user-session=xfce` en LightDM).
- El indicador de idioma de LightDM mostraba `[language_code]`.
- La consola imprimía el aviso legal de Ubuntu (`/etc/legal`): ahora es el propio.
- `ldconfig` se ejecutaba en cada arranque en vivo (1 min 7 s): ahora se deja hecho al construir.
- La construcción fallaba si el repositorio APT publicado todavía no existía.
- `metricas.sh` dejaba el arranque en formato «3min 28s»: ahora lo da en segundos.
- El instalador se colgaba al quitar casper: su `postrm` recargaba el systemd de la sesión en vivo por el `/run` compartido (ahora el chroot tiene su propio `/run`).
- El instalador dejaba casper instalado en la variante robot (`casper-md5check` fallaba en cada arranque): solo se quitan los paquetes en vivo que existen.
- La barra de la opción elegida en GRUB no se dibujaba: sus piezas eran PNG de paleta, que GRUB no lee.
- Quedaban logos de Ubuntu (base-files, Papirus y Plymouth).
- La VM de pruebas se congelaba con mucho disco (VirtualBox sobre Hyper-V): caché de disco del anfitrión y reloj KVM.

## [0.1.0] - 2026-12-12

Primera ISO que arranca: logos en GRUB, Plymouth y LightDM. Resultados en `docs/pruebas/v0.1.0/`.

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
