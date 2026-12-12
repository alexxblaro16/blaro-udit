# ADR-0001 · Base Ubuntu 24.04 LTS, ROS 2 Jazzy y núcleo HWE

- Estado: aceptada · 12/12/2026

## Contexto
ROS 2 es la prioridad número uno. ROS 2 solo tiene paquetes oficiales (Tier 1) para Ubuntu; Jazzy Jalisco va sobre Ubuntu 24.04 y se mantiene hasta mayo de 2029. Humble (Ubuntu 22.04) termina en mayo de 2027. El mini PC del laboratorio puede tener hardware reciente.

## Decisión
- Base: Ubuntu 24.04 LTS (noble) mínimo, creado con `debootstrap --variant=minbase` (sin el metapaquete `ubuntu-minimal`, para no arrastrar marca ni servicios).
- ROS 2 Jazzy desde `packages.ros.org`, con `ros-base` y los nodos de demostración (no `desktop`: RViz y Gazebo pesan cientos de MB y el robot no los necesita; se pueden añadir).
- Núcleo `linux-image-generic-hwe-24.04` con `linux-firmware` y microcódigo Intel y AMD.

## Alternativas descartadas
- **Debian 12/13**: ROS 2 solo da soporte Tier 3; habría que compilar ROS.
- **Ubuntu 22.04 + Humble**: soporte más corto; solo tiene sentido en la Jetson (ADR futuro).
- **Núcleo GA (6.8)**: menos controladores para mini PC de 2025-2026.

## Consecuencias
- Cambiar de base (26.04 y el ROS 2 siguiente) será una versión mayor (2.0).
- rosdep identifica el sistema por `/etc/os-release`: como el ID es `blaro-udit` (ADR-0007), se exporta `ROS_OS_OVERRIDE=ubuntu:24.04:noble`.
