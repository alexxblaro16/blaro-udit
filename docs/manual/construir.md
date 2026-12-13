# Construir la ISO

La ISO se construye **desde cero** con la receta del repositorio: no hay ningún paso manual.

## Requisitos

- Ubuntu 24.04 o posterior (o Debian 12+), con permisos de administrador. En Windows vale **WSL2** con Ubuntu.
- Unos 25 GB libres y conexión a internet (la primera vez descarga ~2 GB).
- Herramientas:

```bash
sudo apt install debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin grub-common \
  mtools dosfstools dpkg-dev reprepro librsvg2-bin imagemagick fonts-dejavu-core
```

## Construir

```bash
git clone https://github.com/alexxblaro16/blaro-udit.git
cd blaro-udit
make iso                  # variante aula (escritorio + robot + redes + instalador)
make iso VARIANT=robot    # variante robot (sin escritorio)
```

Resultado en `out/`:

| Fichero | Qué es |
|---|---|
| `blaro-udit-X.Y.Z-aula-amd64.iso` | La ISO híbrida (USB, Ventoy, DVD, máquina virtual) |
| `….iso.sha256` | Suma para comprobarla: `sha256sum -c ….iso.sha256` |
| `….iso.manifest` | Lista de todos los paquetes y versiones que lleva |

### En WSL2 (Windows)

El directorio de trabajo tiene que estar en el disco de Linux, no en `/mnt/c` (allí no funcionan los permisos ni los dispositivos del chroot). Por defecto ya es `/var/tmp/blaro-udit-build`:

```bash
sudo OUT_DIR=/var/tmp/blaro-out build/build-iso.sh
cp /var/tmp/blaro-out/*.iso /mnt/c/Users/<usuario>/Downloads/
```

Si se lanza desde una terminal de Windows y la terminal se cierra, WSL mata la construcción a medias. Para que siga sola, con su registro:

```powershell
wsl -d Ubuntu -u root -- "/mnt/c/.../blaro-udit/tools/construir-en-wsl.sh" robot   # o aula
wsl -d Ubuntu -- tail -f /var/tmp/blaro-build.log    # acaba en «FIN rc=0» si ha ido bien
```

Ojo: en Windows con Docker Desktop, la distribución de WSL por defecto es `docker-desktop`; hay que nombrar la de Ubuntu (`-d Ubuntu`).

## Qué hace la receta (`build/build-iso.sh`)

| Paso | Qué hace | Dónde |
|---|---|---|
| 1 | Construye los `.deb` propios y genera las imágenes de la identidad visual | `packages/build.sh`, `artwork/generate.sh` |
| 2 | Crea un Ubuntu 24.04 mínimo con `debootstrap --variant=minbase` (con caché) | `build/build-iso.sh` |
| 3 | Dentro del chroot: núcleo HWE, casper, Plymouth, español, perfiles de la variante | `build/chroot-setup.sh`, `config/variants/*.list` |
| 3b | Ganchos opcionales | `build/hooks/*.chroot` |
| 4 | Comprime el sistema en `casper/filesystem.squashfs` (xz) | |
| 5 | GRUB: tema propio; BIOS (`eltorito.img`) y UEFI con shim y GRUB firmados (Secure Boot) | `build/grub-live.cfg` |
| 6 | ISO híbrida con `xorriso` (MBR + GPT + partición EFI) y su SHA256 | |

## Variables útiles

| Variable | Por defecto | Para qué |
|---|---|---|
| `VARIANT` | `aula` | `aula` o `robot` |
| `WORK_DIR` | `/var/tmp/blaro-udit-build` | Directorio de trabajo |
| `OUT_DIR` | `out/` | Dónde dejar la ISO |
| `BASE_MIRROR` | `http://archive.ubuntu.com/ubuntu` | Espejo de Ubuntu (p. ej. `http://es.archive.ubuntu.com/ubuntu`, o `snapshot.ubuntu.com` para fijar versiones) |
| `COMPRESION` | `xz` | `zstd` construye más rápido pero la ISO pesa más |
| `SIN_CACHE` | `0` | `1` para volver a descargar la base |

## Probarla en VirtualBox (Windows)

```powershell
tools\probar-vm.ps1 -Iso out\blaro-udit-X.Y.Z-aula-amd64.iso -Firmware efi   # y -Firmware bios
```

Arranca la ISO sin ventana y guarda una captura cada pocos segundos en `out\capturas-…`.
