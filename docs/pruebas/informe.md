# Informe de pruebas: Blaro-UDIT frente a Kali Linux

> Documento vivo: se completa con cada versión. Las cifras de cada versión están en `docs/pruebas/vX.Y.Z/`.

## 1. Objetivo

Comprobar que Blaro-UDIT cumple los requisitos medibles del enunciado (RNF-01 a RNF-05) y compararla con **Kali Linux 2026.3**, la distribución de referencia que propone el enunciado, en **la misma máquina virtual**.

## 2. Qué se compara y por qué es justo

| Aspecto | Blaro-UDIT | Kali Linux |
|---|---|---|
| Imagen | ISO propia, instalada con `blaro-instalar-texto` | Máquina oficial para VirtualBox (ya instalada) |
| Escritorio | XFCE (perfil Aula) o ninguno (perfil Robot) | Xfce |
| Herramientas | Perfiles Robot + Redes + Aula (Seguridad desde APT) | Metapaquete `kali-linux-default` |
| Estado medido | Instalado en disco, **segundo** arranque | Instalada, **segundo** arranque |

Las dos se miden **instaladas** (no en vivo desde el USB), con el anfitrión sin otras cargas pesadas y en el mismo punto: la pantalla de inicio de sesión gráfica, con una sesión abierta en la consola tty2 desde la que se lanza la medida.

Diferencias que no se pueden igualar y que se tienen en cuenta al leer los resultados:

- Kali incluye cientos de herramientas de seguridad; Blaro-UDIT las deja en un perfil opcional. La comparación de disco no es «a igualdad de herramientas», sino «a igualdad de propósito»: lo que necesita el robot y el aula.
- La máquina de Kali usa BIOS; Blaro-UDIT se prueba en UEFI y en BIOS.

## 3. Máquina virtual de referencia

| Parámetro | Valor |
|---|---|
| Anfitrión | Intel Core i7-13620H, 32 GB, Windows 11, VirtualBox 7.2 |
| VM | 2 núcleos, 4096 MB de RAM, disco SATA, gráficos VMSVGA |
| Red | NAT |

## 4. Método

1. `tools/probar-instalacion.ps1` arranca la ISO, instala en un disco vacío de 40 GB, arranca desde el disco y ejecuta `blaro-pruebas serie`. Todo queda en un fichero del puerto serie y en capturas, sin tocar nada a mano.
2. En Kali se ejecuta el mismo `tests/metricas.sh`, copiado a la VM, en el mismo estado.
3. Métricas:
   - **RAM en reposo:** columna «usado» de `free -m`.
   - **Disco:** espacio usado en `/` (`df`).
   - **Arranque:** total de `systemd-analyze` (firmware + cargador + núcleo + espacio de usuario).
   - **ROS 2:** tiempo desde que se arranca el sistema hasta que `talker` y `listener` se comunican (`blaro-robot-check`).

## 5. Resultados

Medidas del 12/12/2026 (versión 0.2.0 en preparación). Datos completos en `docs/pruebas/v0.2.0/`.

### 5.1 Por qué el segundo arranque

El primer arranque de las dos hace trabajo que no se repite: Kali, recién importada, ejecutó `ldconfig` durante 40 s (76,3 s en total); Blaro-UDIT acababa de instalarse. Por eso se comparan los segundos arranques; los primeros quedan en los ficheros de serie.

### 5.2 Blaro-UDIT (perfil Aula) frente a Kali

| Métrica | Blaro-UDIT | Kali 2026.3 | Objetivo del enunciado (Aula) |
|---|---|---|---|
| Arranque (`systemd-analyze`) | 51,0 s | 28,1 s | < 45 s: **no cumple** |
| RAM en reposo | 502 MB | 476 MB | < 900 MB: cumple |
| Disco usado | 7,0 GB | 16,4 GB | < 12 GB: cumple |
| Tamaño de la ISO | 1,8 GB | (sin ISO propia) | < 4 GB: cumple |
| Paquetes | 1.368 | 2.915 | |
| ROS 2 talker/listener | funciona (6 mensajes) | no incluido | < 5 min: cumple |
| Instalación | 7 min 25 s (`blaro-instalar-texto`) | (máquina ya instalada) | |

### 5.3 Dónde se va el tiempo de arranque de Blaro-UDIT

- **Núcleo e initramfs: 20,2 s.** El initramfs llevaba todos los módulos y gzip (faltaba `zstd`).
- **El disco aparece a los 12 s** (`dev-sda2.device` 8,9 s).
- **NetworkManager: 11,1 s**, en la cadena crítica hasta `network.target`.

Cambios ya hechos para la siguiente medida: initramfs con zstd y, en el equipo instalado, solo los módulos de su hardware (`MODULES=dep`).

### 5.4 Versión 0.2.0 (13/12): las dos variantes, instaladas en disco

Misma VM de referencia, **con la ventana de VirtualBox abierta** (`-Ventana`). Sin ventana, Windows deja sin CPU a la VM cuando el PC está sin usar y las medidas salían 2-3 veces más lentas (ver `v0.2.0/resultados.md`). Instalación con `blaro-instalar-texto` y tres arranques seguidos con `tools/medir-arranque.ps1`.

| Métrica | Aula 0.2.0 | Robot 0.2.0 | Objetivo Aula | Objetivo Robot |
|---|---|---|---|---|
| Arranque (3 medidas) | 5,8 · 6,7 · 7,3 s | 7,1 · 6,8 · 5,6 s | < 45 s ✔ | < 30 s ✔ |
| RAM en reposo | 319-337 MB | 212-221 MB | < 900 MB ✔ | < 400 MB ✔ |
| Disco usado | 6,95 GB | 5,1 GB | < 12 GB ✔ | < 6 GB ✔ |
| Tamaño de la ISO | 1,94 GB | 1,51 GB | < 4 GB ✔ | < 4 GB ✔ |
| Instalación | 2 min 30 s | 2 min | | |
| `blaro-robot-check` | 10 de 10 | 12 de 12 | | |

Qué ha bajado el arranque de 51 s a unos 7 s:

1. initramfs con zstd y solo los módulos del equipo (`MODULES=dep`).
2. Inicio de sesión y SSH que ya no esperan a la red (ADR-0009): ahora `multi-user.target` llega en unos 2 s y NetworkManager tarda menos de 1 s.
3. NetworkManager gestiona el cable (antes lo dejaba «unmanaged» y el robot no tenía IP).
4. Medir con la VM en ventana: parte de la mejora es del método, no del sistema. **Kali se midió (28,1 s) sin ventana**; para comparar en igualdad hay que volver a medirla así.

## 6. Conclusiones

- **Versión 0.2.0:** Blaro-UDIT cumple **todos** los objetivos medibles del enunciado en las dos variantes (arranque, RAM, disco, ISO, ROS 2), medidos en la VM de referencia.
- Frente a Kali usa **menos de la mitad de disco** y la mitad de paquetes, con RAM parecida, llevando ROS 2 y su escritorio.
- Pendiente: repetir la medida de Kali con la VM en ventana, y medir en el mini PC real (disco NVMe, sin virtualización).

<details><summary>Conclusiones de la versión 0.1.0 (12/12)</summary>

- Blaro-UDIT cumple los objetivos de RAM, disco, tamaño de ISO y ROS 2 del perfil Aula, con **menos de la mitad de disco que Kali** y la mitad de paquetes.
- En RAM está a la par de Kali (+26 MB), aunque Blaro-UDIT lleva ROS 2 y su escritorio cargado.
- El **arranque es el punto débil**: 51 s frente a 28 s de Kali y por encima de los 45 s pedidos. Está identificado (initramfs, aparición del disco, NetworkManager) y se vuelve a medir con los cambios del apartado 5.3.
- Falta medir el perfil Robot (sin escritorio; objetivo < 30 s y < 400 MB) y el arranque en el mini PC real, donde el disco es NVMe y no virtual.

</details>
