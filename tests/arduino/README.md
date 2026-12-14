# Prueba del Arduino (RF-07)

`eco_blaro/eco_blaro.ino` responde `PONG <ms>` a `PING` y `ECO: <línea>` a cualquier otra línea, a 115200 baudios.

## Con un Arduino real

```bash
arduino-cli core install arduino:avr
arduino-cli compile --fqbn arduino:avr:uno tests/arduino/eco_blaro
arduino-cli upload -p /dev/ttyACM0 --fqbn arduino:avr:uno tests/arduino/eco_blaro
blaro-robot-check --serie
```

## Sin Arduino (máquina virtual)

`tools/probar-robot.ps1 -Vm Blaro-UDIT-instalada-efi-robot -Ventana` conecta el segundo puerto serie
de la VM a `tools/arduino-falso.py`, que responde igual que el sketch, y ejecuta
`blaro-robot-check --serie --puerto /dev/ttyS1`. Resultados en `docs/pruebas/v0.3.0/`.
