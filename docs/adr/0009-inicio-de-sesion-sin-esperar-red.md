# ADR-0009: El inicio de sesión no espera a que la red esté configurada

- **Estado:** aceptada (13/12/2026)
- **Contexto de la medida:** `docs/pruebas/v0.2.0/resultados.md`

## Contexto

El requisito RNF de arranque pide menos de 30 s en el perfil Robot y menos de 45 s en el perfil Aula. Con la variante robot instalada en VirtualBox, la cadena crítica del arranque era:

```
multi-user.target → getty.target → getty@tty1 → systemd-user-sessions
  → network.target → NetworkManager.service (+9-10 s)
```

`systemd-user-sessions.service` es la unidad que permite entrar (consola y LightDM). Va ordenada `After=network.target` por si los directorios personales están en un servidor de red (NFS). En Blaro-UDIT no lo están nunca, pero esa orden hacía que el inicio de sesión esperase a que NetworkManager terminase de arrancar.

## Decisión

`udit-base` genera `/etc/systemd/system/systemd-user-sessions.service`: una copia de la unidad original sin `network.target` en `After=`. NetworkManager sigue arrancando a la vez; solo deja de estar en el camino del inicio de sesión.

- Se hace con una copia completa porque systemd no deja quitar dependencias `After=` con un fichero `.d`.
- Para que una actualización de systemd no la deje anticuada, `udit-base` declara un **disparador de dpkg** (`DEBIAN/triggers`) sobre la unidad original: cada vez que systemd la cambia, el `postinst` la vuelve a generar.
- Al desinstalar `udit-base`, `postrm` borra la copia (solo si es la generada).
- `tests/sesiones-sin-red.sh` (en `make pruebas` y en la CI) comprueba que la copia no lleva `network.target` y conserva el resto.

### Segunda parte: SSH por socket

Con el primer cambio ya aplicado, la medida del aula (ISO 0.2.0 de las 18:51) mostró la siguiente unidad que esperaba a la red:

```
graphical.target → multi-user.target → ssh.service → network.target → NetworkManager.service (+13,6 s)
```

`ssh.service` va `After=network.target`. Ubuntu 24.04 trae SSH **activado por socket** (`ssh.socket`): systemd escucha en el puerto 22 desde el principio y arranca `sshd` con la primera conexión, sin esperar a la red. El instalador y `udit-robot` activaban el servicio clásico; ahora activan el socket y desactivan el servicio. `blaro-pruebas` comprueba que `ssh.socket` esté activo. La clave del equipo (`blaro-claves-ssh.service`) se crea antes que el socket.

## Alternativas descartadas

- **Desactivar `NetworkManager-wait-online`:** no estaba en la cadena; no cambia nada.
- **Quitar el complemento `ifupdown` de NetworkManager:** medido, no cambia su tiempo de arranque (2,1-2,5 s frente a 2,3 s en reposo).
- **Cambiar a systemd-networkd en el robot:** arranca antes, pero rompe la configuración de Wi-Fi con `nmcli`/`nmtui` que usan el aula y los manuales; demasiado cambio para la fecha de entrega.

## Consecuencias

- Se puede entrar antes de que la red tenga IP. Para el robot no importa (ROS 2 y SSH no dependen de que se haya entrado en la consola).
- Si algún día se montan directorios personales por red, hay que deshacerlo: `rm /etc/systemd/system/systemd-user-sessions.service && systemctl daemon-reload`.
