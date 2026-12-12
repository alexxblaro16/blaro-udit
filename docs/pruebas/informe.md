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
| Estado medido | Instalado en disco, primer arranque tras instalar | Instalado en disco, primer arranque |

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

*(Se completan en la versión 0.2.0.)*

## 6. Conclusiones

*(Pendiente.)*
