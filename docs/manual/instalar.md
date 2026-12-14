# Instalar Blaro-UDIT en el mini PC

## Antes de empezar

- La ISO **aula** en un USB (con Ventoy o grabada con balenaEtcher/Rufus en modo DD).
- El mini PC con al menos 16 GB de disco y 2 GB de RAM (recomendado 8 GB de RAM y 64 GB para la IA).
- Teclado, ratón y pantalla para la instalación; después el robot se puede manejar por SSH.
- **Se borra el disco del mini PC** si eliges «Borrar disco».

## Pasos

1. Enchufa el USB y arranca el mini PC pulsando la tecla del menú de arranque (en la mayoría de mini PC es **F7, F11 o F12**; si no, entra en la BIOS con **Supr** o **F2** y pon el USB el primero).
   Secure Boot puede quedarse activado: la ISO usa el cargador firmado.
2. En el menú con los logos de UDIT y ROBITA-LAB, deja la primera opción, **«Instalar Blaro-UDIT»** (se elige sola a los 10 s).
3. Al cargar el escritorio, el instalador se abre solo. Si eliges «Probar Blaro-UDIT», ábrelo cuando quieras con el icono **«Instalar Blaro-UDIT»** del escritorio (o con `blaro-instalar`).
4. El instalador pregunta: idioma (español), zona horaria (Madrid), teclado (español), disco (recomendado: «Borrar disco»; se puede cifrar), y el usuario y la contraseña.
5. Al terminar, marca «Reiniciar ahora» y **quita el USB** cuando lo pida.
6. El mini PC arranca solo desde el disco: menú de GRUB con los logos, carga con Plymouth e inicio de sesión.

## Después de instalar

```bash
blaro-perfil                    # qué perfiles hay
blaro-robot-check               # comprobación del robot (ROS 2, Arduino, audio, IA)
sudo blaro-ia instalar          # voz neuronal, RAG y modelos (necesita internet)
blaro-perfil instalar seguridad # si hace falta el perfil de seguridad
blaro-perfil modo robot         # que arranque sin escritorio (menos memoria)
```

`blaro-pruebas` comprueba también que el equipo resuelve nombres (sección «dns»): sin eso no funcionan `apt update` ni el repositorio de Blaro-UDIT.

El usuario creado ya está en los grupos `dialout` (Arduinos), `audio`, `video` y `wireshark`.

## Manejar el robot en remoto

El servidor SSH queda activo. Desde otro equipo de la misma red:

```bash
ssh usuario@IP-DEL-ROBOT          # la IP la muestra «hostname -I» en el robot
```

## Instalar sin escritorio (variante robot)

La ISO **robot** no lleva escritorio ni instalador gráfico. Se instala desde la consola con `blaro-instalar-texto`, que también funciona en la ISO aula:

```bash
lsblk                                   # mira cuál es el disco del mini PC (p. ej. /dev/nvme0n1)
sudo blaro-instalar-texto --disco /dev/nvme0n1 --usuario udito --equipo robot-01 --modo robot
```

Pide la contraseña dos veces y que escribas `BORRAR` para confirmar. Después:

1. Hace dos particiones GPT: la EFI (512 MB), o la de arranque de BIOS (1 MB) si el equipo arranca en modo antiguo, y el sistema en ext4.
2. Copia el sistema del USB al disco (`unsquashfs`), crea el `fstab` y un fichero de intercambio de 2 GB (`--swap 0` para no crearlo).
3. Crea el usuario en los grupos `sudo`, `dialout`, `audio`, `video` y `wireshark`, y bloquea la cuenta de `root`.
4. Quita lo que solo sirve en vivo (casper y el instalador gráfico) y genera un identificador de máquina nuevo, para que cada robot tenga el suyo.
5. Instala GRUB (UEFI con Secure Boot, más la copia de respaldo en `EFI/BOOT`, o BIOS).

Tarda unos 3-5 minutos. Se niega a instalar sobre el propio USB desde el que has arrancado.
