# Resultados de la versión 0.1.0 (primera ISO)

- Fecha: 12/12/2026
- ISO: `blaro-udit-0.1.0-aula-amd64.iso`, 1.890.056.192 bytes (1,8 GB)
- SHA256: `56cda3a15853662cc0868e972aa70a59e75461f17eb0ad974cdc968a3d2c07e5`
- VM: VirtualBox 7.2, UEFI, 2 núcleos y 4096 MB (ver `../README.md`). Arranque **en vivo** desde la ISO.
- Anfitrión ocupado: durante la prueba WSL estaba construyendo, así que los tiempos son peores que los reales. La comparación con Kali se hace en la 0.2.0, con las dos instaladas en disco y el anfitrión libre.

## Identidad (RF-10)

| Pantalla | Resultado | Captura |
|---|---|---|
| Menú de arranque (GRUB) | Logos de UDIT, ROBITA-LAB y Blaro-UDIT, opciones en español | `capturas/01-grub.png` |
| Carga (Plymouth) | Logos y anillo de puntos animado | `capturas/02-plymouth.png` |
| Inicio de sesión (LightDM) | Fondo y logos propios | `capturas/03-lightdm.png` |
| Consola | `/etc/issue` y bienvenida propios | `capturas/04-consola.png` |
| `os-release` y `lsb_release` | `Blaro-UDIT 0.1.0` | `serie-arranque.txt` |

Fallos encontrados y corregidos para la 0.2.0:

1. La barra de la opción elegida en GRUB no se veía (faltaban piezas del estilo *pixmap*).
2. La sesión en vivo no entraba sola en el escritorio (LightDM sin `user-session`).
3. El indicador de idioma de LightDM mostraba `[language_code]`.
4. La consola seguía imprimiendo el aviso legal de Ubuntu (`/etc/legal`).

## Métricas (en vivo, orientativas)

| Métrica | Valor | Meta (perfil Aula) |
|---|---|---|
| RAM usada en reposo (pantalla de inicio de sesión) | 474 MB | < 900 MB |
| Tamaño del sistema comprimido (`filesystem.squashfs`) | 1,7 GB | — |
| Tamaño de la ISO | 1,8 GB | < 4 GB |
| Servicios con fallos | 0 | 0 |
| Arranque (systemd-analyze) | 208,5 s | < 45 s |

**El arranque no cumple todavía.** Desglose (`serie-arranque.txt`):

- `ldconfig.service` tardó 1 min 7 s y está en la cadena crítica: systemd lo ejecuta porque `/usr` es más reciente que `/etc/.updated`. Corregido en la receta (`ldconfig` y `touch /etc/.updated /var/.updated` al final).
- `casper-md5check` (1 min 7 s) comprueba la integridad del USB, pero va después de `multi-user.target` y con prioridad mínima: no retrasa el escritorio.
- El núcleo tardó 47 s porque el anfitrión estaba construyendo la ISO a la vez (Hyper-V + WSL + VirtualBox).

Hay que repetir la medida en la 0.2.0, con el sistema instalado y el anfitrión libre.
