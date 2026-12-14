# Resultados de la versión 0.3.0 · Perfil Robot (14/12/2026)

ISO: `blaro-udit-0.3.0-robot-amd64.iso` (1,5 GB, SHA256 `da743abacaf67f049ff3bba0a0ffbc35d0858c64d1f9183a63268397387966cf`).
Máquina virtual de referencia: VirtualBox 7.2, UEFI, 2 núcleos, 4 GB, en ventana (`-Ventana`).

## Criterios de la fase 3

| Criterio | Cómo se comprueba | Resultado |
|---|---|---|
| Instalación en disco | `tools/probar-instalacion.ps1 -Modo robot -Ventana` | Correcta en 2 min 9 s; `blaro-pruebas` 12/12 |
| RF-06 · ROS 2: talker y listener se comunican | `blaro-robot-check` | 6 mensajes recibidos (talker C++, listener Python) |
| RF-07 · Arduino por puerto serie | `blaro-robot-check --serie --puerto /dev/ttyS1` con `tools/arduino-falso.py` | `PONG 89933` |
| RNF-05 · ROS 2 operativo en < 5 min | `tools/probar-robot.ps1` cronometra desde que se enciende la VM | 135 s (en tres pasadas: 146, 145 y 135 s) |
| El sketch de prueba compila | `arduino-cli 1.6.0 compile --fqbn arduino:avr:uno tests/arduino/eco_blaro` (en WSL, con el binario de la ISO) | 3.814 bytes (11 %), RAM 238 bytes (11 %) |
| `blaro-robot-check` en verde | — | 14 bien, 0 fallos |

Los 135 s incluyen el arranque (unos 70 s hasta el inicio de sesión en la VM, que va más lenta que el
hardware real porque VirtualBox funciona sobre Hyper-V), escribir el usuario y la contraseña con el
teclado virtual y los 12 s de la prueba de talker y listener.

## Arduino simulado

No hay un Arduino conectado al PC de pruebas. `tools/arduino-falso.py` (solo librería estándar)
responde como el sketch `tests/arduino/eco_blaro`: `PONG <ms>` a `PING` y `ECO: <línea>` al resto.
VirtualBox expone el segundo puerto serie de la VM como servidor TCP; dentro del robot es `/dev/ttyS1`.

Lo que valida: que el robot instalado abre un puerto serie como usuario normal (grupo `dialout`),
habla a 115200 baudios con pyserial y entiende el protocolo del sketch. Lo que **no** valida: la
detección por USB (`/dev/ttyACM*`), el enlace `/dev/arduino/<serie>` de las reglas udev y subir el
sketch a la placa. Eso queda para la prueba con un Arduino real (fase 5, con el mini PC).

## Fallos encontrados al montar la prueba

1. **El simulador no arrancaba.** `Start-Process` de PowerShell 5.1 no entrecomilla los argumentos
   con espacios («AÑO 2\Sistemas Operativos»): Python recibía la ruta partida. La prueba daba
   «sin respuesta» y parecía un fallo del robot. Ahora se entrecomilla y el script comprueba que el
   simulador está vivo antes de encender la VM.
2. **Basura del firmware en el puerto.** El firmware UEFI de VirtualBox escribe su consola (borrados
   de pantalla `ESC[2J`...) en todos los puertos serie al arrancar; esa basura se pegaba delante del
   `PING` y el simulador contestaba `ECO:`. Un Arduino real no lo ve porque se reinicia al abrir el
   puerto; el simulado descarta esas secuencias para comportarse igual.
3. **`blaro-robot-check --serie` no fallaba nunca.** El PING solo se mostraba como información.
   Ahora exige `PONG` y, si se pide `--serie` sin ningún Arduino, cuenta como fallo.

## Pendiente

- `arduino-cli board list` intenta descargar el índice de librerías y, sin DNS en la VM, escribe un
  error (no afecta al resultado). Se puede silenciar en la 0.4.0.
- Arduino real por USB, voz neuronal y RAG (`blaro-ia instalar`) en el mini PC.
