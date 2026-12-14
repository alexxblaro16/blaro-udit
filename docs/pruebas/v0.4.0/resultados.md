# Resultados de la versión 0.4 · Repositorio APT y perfiles (14/12/2026)

Repositorio: https://alexxblaro16.github.io/blaro-udit/apt (rama `gh-pages`), firmado con la clave
Ed25519 `D339 3800 FAAD 71C3 397D 6846 C3E0 0A8D 0487 A356`. Sistema de prueba: robot instalado desde
`blaro-udit-0.4.0-robot-amd64.iso` en la VM de referencia (UEFI, en ventana).

## Criterio de la fase 4

| Criterio | Cómo se comprueba | Resultado |
|---|---|---|
| El repositorio está publicado y firmado | `gpgv --keyring blaro-udit.gpg InRelease` desde fuera | «Good signature from Blaro-UDIT APT» |
| El sistema instalado lo usa sin tocar nada | `apt-get update` en el robot | Descarga `InRelease` y `Packages` por HTTPS, con `Signed-By` de `udit-base` |
| Perfil Redes instalable desde el repositorio | `apt-get install -y udit-redes` | Instalado; `nmap` 7.94 y `tshark` 4.2.2 funcionan |
| Perfiles Seguridad y Aula instalables | `apt-get install -s udit-seguridad` / `udit-aula` | Se resuelven sin errores: 353 y 531 paquetes |
| `apt upgrade` de prueba | Se publica la 0.4.1 y, en el robot, `apt-get update && apt-get upgrade` | Los 6 paquetes `udit-*` pasan de 0.4.0 a 0.4.1; el cambio llega (`blaro-robot-check` ya no llama a `arduino-cli board list` sin placas) |

Seguridad y Aula se comprobaron con simulación (`-s`) porque bajan varios GB; Redes se instaló de verdad.

## También en esta versión (fase 5, lo que se puede hacer sin hardware)

| Prueba | Resultado |
|---|---|
| Robot instalado en **BIOS** (hasta ahora solo UEFI) | Instalación en 2 min 10 s, `blaro-pruebas` 12/12, arranque 7,0 s |
| Aula 0.4.1 en UEFI, tres arranques | 6,0 · 7,1 · 6,7 s; RAM 305-337 MB; disco 7,0 GB; resuelve nombres |
| Kali 2026.3 en la misma VM, en ventana | 7,6 · 6,6 · 8,8 s; RAM 486-507 MB; disco 16,4 GB |

## Fallos encontrados

1. **Ningún equipo instalado resolvía nombres** (aula y robot, también en la 0.2.0 y la 0.3.0).
   La construcción enlaza `/etc/resolv.conf` al fichero de `systemd-resolved`, pero ese paquete no
   se instalaba (en `debootstrap --variant=minbase` no viene). Había red e IP, pero `apt update`,
   `git clone` o `arduino-cli` no llegaban a ningún sitio. `udit-base` depende ahora de
   `systemd-resolved` y `libnss-resolve`, la construcción deja preparado el fichero en `/run` para no
   quedarse sin DNS dentro del chroot, y `blaro-pruebas` tiene una sección «dns». Ninguna prueba lo
   había detectado porque todas se hacían sin salir a Internet.
2. **El repositorio no estaba publicado.** La CI no puede firmar sin el secreto
   `APT_GPG_PRIVATE_KEY`. Mientras no esté, `tools/publicar-apt.sh` lo firma desde el PC con la copia
   local de la clave (anillo temporal que se borra) y deja el resultado en la rama `gh-pages`.
3. **Índice de APT cortado a 60 MiB (fallo de las pruebas, no de la distro).** Seguridad y Aula
   salían «no instalables»: el índice de `universe` medía exactamente 62.914.560 bytes y le faltaba
   el final del alfabeto. Las pruebas apagan la VM en caliente (como desenchufarla) y el sistema aún
   no había escrito en disco el índice que acababa de descargar. Como el índice de `noble` no cambia,
   `apt update` no lo vuelve a bajar y el corte se queda. Repetido dos veces y medido antes y después.
   Las pruebas hacen ahora `sync` antes de apagar.

## Pendiente

- Poner el secreto `APT_GPG_PRIVATE_KEY` en GitHub para que la CI publique sola.
- Instalar Seguridad entera en el mini PC (GVM y Metasploit pesan varios GB) y comprobar sus servicios.
