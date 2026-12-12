# Entorno común de Blaro-UDIT
# rosdep reconoce los sistemas por el ID de /etc/os-release; Blaro-UDIT es Ubuntu 24.04 por dentro
export ROS_OS_OVERRIDE=ubuntu:24.04:noble
export ROS_DISTRO=jazzy
# ROS 2 listo en cada terminal (si el perfil robot está instalado)
if [ -f /opt/ros/jazzy/setup.sh ] && [ -z "${AMENT_PREFIX_PATH:-}" ]; then
  . /opt/ros/jazzy/setup.sh
fi
# Comunicación ROS 2 solo dentro del propio equipo salvo que se cambie (evita mezclar robots en el aula)
export ROS_AUTOMATIC_DISCOVERY_RANGE="${ROS_AUTOMATIC_DISCOVERY_RANGE:-SUBNET}"
