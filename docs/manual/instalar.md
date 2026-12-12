# Instalar Blaro-UDIT en el mini PC

## Antes de empezar

- La ISO **aula** en un USB (con Ventoy o grabada con balenaEtcher/Rufus en modo DD).
- El mini PC con al menos 16 GB de disco y 2 GB de RAM (recomendado 8 GB de RAM y 64 GB para la IA).
- Teclado, ratón y pantalla para la instalación; después el robot se puede manejar por SSH.
- **Se borra el disco del mini PC** si eliges «Borrar disco».

## Pasos

1. Enchufa el USB y arranca el mini PC pulsando la tecla del menú de arranque (en la mayoría de mini PC es **F7, F11 o F12**; si no, entra en la BIOS con **Supr** o **F2** y pon el USB el primero).
   Secure Boot puede quedarse activado: la ISO usa el cargador firmado.
2. En el menú con los logos de UDIT y ROBITA-LAB, elige **«Probar Blaro-UDIT»**.
3. En el escritorio, doble clic en **«Instalar Blaro-UDIT»** (o ejecuta `blaro-instalar`).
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

El usuario creado ya está en los grupos `dialout` (Arduinos), `audio`, `video` y `wireshark`.

## Manejar el robot en remoto

El servidor SSH queda activo. Desde otro equipo de la misma red:

```bash
ssh usuario@robot-XXXX.local     # o la IP que muestra «ip a» en el robot
```
