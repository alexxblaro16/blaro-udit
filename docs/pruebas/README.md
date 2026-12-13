# Pruebas de Blaro-UDIT

| Prueba | Qué comprueba | Cómo se ejecuta | Dónde |
|---|---|---|---|
| `tests/estaticas.sh` | Paquetes bien formados, herramientas obligatorias en cada perfil, sintaxis de los scripts, sin logos de Ubuntu en los fuentes, documentación | `make pruebas` | Repositorio (CI en cada cambio) |
| `tools/probar-vm.ps1` | La ISO arranca en BIOS y UEFI; capturas de GRUB, Plymouth y LightDM | PowerShell, VirtualBox | Windows |
| `tools/probar-instalacion.ps1` | Instalación automática en un disco vacío, arranque desde el disco y `blaro-pruebas` (aula o robot) | PowerShell, VirtualBox | Windows |
| `tools/probar-ventoy.sh` + `.ps1` | USB con Ventoy: arranca con persistencia, escribe, reinicia y comprueba que lo escrito sigue | WSL + VirtualBox | Windows |
| `blaro-robot-check` | ROS 2 (talker/listener), colcon, rosdep, rclpy, Arduino y puerto serie, audio, voz, IA | En el sistema arrancado | Blaro-UDIT |
| `tests/herramientas.sh` | Las herramientas de cada perfil instalado se ejecutan | En el sistema arrancado | Blaro-UDIT |
| `tests/sin-ubuntu.sh` | No aparece la marca de Ubuntu | En el sistema arrancado | Blaro-UDIT |
| `tests/metricas.sh` | RAM en reposo, disco, arranque | En Blaro-UDIT y en Kali, misma VM | Ambos |

Los resultados de cada versión se guardan en `docs/pruebas/vX.Y.Z/` (capturas, CSV de métricas y salida de las pruebas), y el informe final en `docs/pruebas/informe-v1.0.md` (entregable 6, también en PDF).

## Máquina virtual de referencia

Misma configuración para Blaro-UDIT y para Kali Linux 2026.3 (máquina oficial para VirtualBox):

| Parámetro | Valor |
|---|---|
| Anfitrión | Intel Core i7-13620H, 32 GB, Windows 11, VirtualBox 7.2 |
| CPU / RAM de la VM | 2 núcleos / 4096 MB |
| Firmware | UEFI (y BIOS para la prueba de arranque) |
| Disco | 40 GB, SATA (AHCI) |
| Gráficos | VMSVGA, 64 MB |
