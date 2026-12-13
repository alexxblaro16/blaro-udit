# USB con Ventoy y persistencia

Ventoy permite llevar varias ISO en un mismo pincho y arrancar la que quieras. Con un fichero de **persistencia**, Blaro-UDIT conserva los cambios (programas instalados, ficheros, ajustes) entre arranques.

## 1. Preparar el pincho (una vez)

1. Descarga Ventoy de [ventoy.net](https://www.ventoy.net) e instálalo en el pincho con `Ventoy2Disk`.
   **Cuidado:** comprueba dos veces que el disco elegido es el pincho; Ventoy lo borra.
2. Copia la ISO (`blaro-udit-X.Y.Z-aula-amd64.iso`) a la carpeta `iso/` del pincho (créala).

Con esto ya arranca en vivo, sin guardar cambios.

## 2. Añadir la persistencia

### Crear el fichero

En Linux o WSL2, desde el repositorio:

```bash
sudo tools/crear-persistencia.sh 8192 persistence-blaro-udit.dat   # 8 GB
```

Crea un fichero ext4 con la etiqueta **`casper-rw`**, que es la que busca casper (el sistema de arranque en vivo de Ubuntu y de Blaro-UDIT). Copia el `.dat` a la carpeta `persistence/` del pincho.

> El fichero no puede pasar de 4 GB si la partición de Ventoy está en FAT32; con exFAT (lo que pone Ventoy por defecto) no hay ese límite.

### Decirle a Ventoy qué persistencia va con qué ISO

Crea en el pincho el fichero `ventoy/ventoy.json`:

```json
{
  "persistence": [
    {
      "image": "/iso/blaro-udit-X.Y.Z-aula-amd64.iso",
      "backend": "/persistence/persistence-blaro-udit.dat",
      "autosel": 1
    }
  ]
}
```

## 3. Arrancar

1. Arranca el equipo desde el pincho (tecla F12, F11, F8 o Esc según la marca; en el mini PC, ver [instalar.md](instalar.md)).
2. En el menú de Ventoy elige la ISO de Blaro-UDIT. Ventoy pregunta si usar la persistencia: elige el fichero.
3. En el menú de Blaro-UDIT (fondo con los logos) elige **«Probar Blaro-UDIT guardando los cambios»**.

## 4. Comprobar que funciona

```bash
echo "hola desde el USB" > ~/prueba-persistencia.txt
sudo apt install -y cowsay
```

Reinicia, vuelve a arrancar con persistencia y comprueba que `~/prueba-persistencia.txt` y `cowsay` siguen ahí. Con `findmnt /cow` o `mount | grep casper-rw` se ve que la capa de escritura es el fichero de persistencia.

## Problemas frecuentes

| Problema | Solución |
|---|---|
| Los cambios no se guardan | Arranca con la entrada «…guardando los cambios» (lleva `persistent`) y comprueba la etiqueta: `sudo e2label persistence-blaro-udit.dat` debe decir `casper-rw` |
| Pantalla negra tras el menú | Entrada «Modo seguro (gráficos básicos)» (`nomodeset`) |
| Secure Boot bloquea Ventoy | La primera vez Ventoy pide registrar su clave (`Enroll key`); Blaro-UDIT ya va firmada |
| El USB va lento | Usa un pincho USB 3 y conéctalo a un puerto azul; la persistencia escribe mucho |

## Prueba automática sin pincho (para el desarrollo)

Para comprobar la persistencia en cada versión sin borrar un pincho de verdad, el repositorio la simula en una máquina virtual:

```powershell
# 1. «Pincho» de 8 GB en un fichero, con Ventoy 1.1.18 oficial (se comprueba su SHA256),
#    la ISO en /iso, 2 GB de persistencia casper-rw en /persistence y ventoy.json
wsl -d Ubuntu -u root -- tools/probar-ventoy.sh /var/tmp/blaro-out/blaro-udit-X.Y.Z-aula-amd64.iso /var/tmp/ventoy-prueba.img 8 2048
# 2. Lo arranca en VirtualBox como disco USB, elige la ISO y «…guardando los cambios», escribe
#    un fichero en el directorio personal y otro en /etc, reinicia y comprueba que siguen ahí
tools\probar-ventoy.ps1 -Img \\wsl.localhost\Ubuntu\var\tmp\ventoy-prueba.img
```

El resultado queda en `out\ventoy-Blaro-UDIT-ventoy\serie.txt`, que acaba en `PERSISTENCIA: OK` o `PERSISTENCIA: FALLO`, con capturas de los menús de Ventoy y de Blaro-UDIT. Los resultados de cada versión se copian a `docs/pruebas/vX.Y.Z/`.

Dos detalles de WSL: su núcleo no trae exFAT (la partición de Ventoy se monta con `exfat-fuse`) y `Ventoy2Disk.sh` necesita `parted`; el script instala los dos si faltan.

## Si Ventoy enseña «Boot in normal mode / Boot in grub2 mode»

En la prueba del 13/12 (versión 0.2.0, en VirtualBox), el segundo arranque con persistencia enseñó ese submenú y «normal mode» falló con `error: cannot load image`. Elige **«Boot in grub2 mode»** y después, en el menú de Blaro-UDIT, **«…guardando los cambios»**: arranca y conserva lo guardado. Falta confirmar si pasa también en un pincho real.
