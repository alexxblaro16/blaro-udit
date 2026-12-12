# ADR-0007 · Identidad propia y retirada de la marca Ubuntu

- Estado: aceptada · 12/12/2026

## Contexto
La política de marcas de Canonical no permite que una distribución derivada use el nombre ni los logos de Ubuntu. El enunciado pide que no aparezca ninguna marca de Ubuntu y que los logos de UDIT y ROBITA-LAB se vean desde el arranque.

## Decisión
- Nombre **Blaro-UDIT**, `ID=blaro-udit`, `ID_LIKE="ubuntu debian"`. Se conservan `VERSION_CODENAME=noble` y `UBUNTU_CODENAME=noble` porque los repositorios (ROS 2, Mozilla…) los usan para elegir paquetes; son datos técnicos, no marca visible.
- Los ficheros de Ubuntu que muestran su nombre (`/usr/lib/os-release`, `/etc/lsb-release`, `/etc/issue`, `/etc/issue.net` y los textos de ayuda del mensaje de bienvenida) se apartan con **`dpkg-divert`** en `udit-branding` y se sustituyen por los propios. Así las actualizaciones de `base-files` no los pisan ni preguntan, y al quitar el paquete vuelve todo a su sitio.
- No se instalan los temas de Plymouth de Ubuntu ni sus fondos; GRUB muestra «Blaro-UDIT» (`GRUB_DISTRIBUTOR`).

## Consecuencias
- Programas que comprueban `ID=ubuntu` pueden no reconocer el sistema. rosdep se arregla con `ROS_OS_OVERRIDE`; si aparece otro caso, se documenta aquí.
- `tests/sin-ubuntu.sh` busca restos visibles de la marca.
