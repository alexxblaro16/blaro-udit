#!/bin/bash
# Comprueba que las herramientas de cada perfil instalado se ejecutan (criterio RF-08).
set -uo pipefail
F=0; T=0
prueba() { # prueba <perfil> <nombre> <orden>
  T=$((T+1))
  if timeout 60 bash -c "$3" >/dev/null 2>&1; then printf '  [ok] %-16s %s\n' "$1" "$2"
  else printf '  [FALLO] %-13s %s  (%s)\n' "$1" "$2" "$3"; F=$((F+1)); fi
}
tiene() { dpkg -s "$1" >/dev/null 2>&1; }

if tiene udit-redes; then
  prueba redes Wireshark "tshark --version"
  prueba redes nmap "nmap --version"
  prueba redes tcpdump "tcpdump --version"
  prueba redes iperf3 "iperf3 --version"
  prueba redes mtr "mtr --version"
  prueba redes traceroute "traceroute --version || traceroute 2>&1 | grep -qi usage"
  prueba redes dig "dig +short localhost @127.0.0.53 || dig -v"
  prueba redes nslookup "nslookup -version || command -v nslookup"
fi
if tiene udit-seguridad; then
  prueba seguridad ufw "ufw --version"
  prueba seguridad nftables "nft --version"
  prueba seguridad Suricata "suricata -V"
  prueba seguridad Lynis "lynis --version"
  prueba seguridad fail2ban "fail2ban-client --version"
  prueba seguridad OpenVAS "command -v gvm-setup || command -v gvmd"
  prueba seguridad OpenSSH "ssh -V"
  prueba seguridad Metasploit "command -v msfconsole"
  prueba seguridad Burp "command -v burpsuite"
  prueba seguridad ZAP "command -v zaproxy"
  prueba seguridad John "john --list=build-info || john 2>&1 | grep -qi john"
  prueba seguridad Hydra "hydra -h 2>&1 | grep -qi hydra"
  prueba seguridad aircrack-ng "aircrack-ng --help 2>&1 | grep -qi aircrack"
  prueba seguridad Sleuthkit "fls -V"
  prueba seguridad Autopsy "command -v autopsy"
  prueba seguridad pandas "python3 -c 'import pandas'"
fi
if tiene udit-robot; then
  prueba robot "ROS 2" "bash -c 'source /opt/ros/jazzy/setup.bash && ros2 pkg list | grep -q demo_nodes_cpp'"
  prueba robot colcon "colcon version-check || command -v colcon"
  prueba robot rosdep "rosdep --version"
  prueba robot arduino-cli "arduino-cli version"
  prueba robot pyserial "python3 -c 'import serial'"
  prueba robot OpenCV "python3 -c 'import cv2'"
  prueba robot espeak-ng "espeak-ng --version"
  prueba robot llama.cpp "llama-cli --version"
  prueba robot git "git --version"
fi
if tiene udit-aula; then
  prueba aula Firefox "firefox --version"
  prueba aula VSCodium "codium --version --no-sandbox --user-data-dir /tmp/codium-prueba"
  prueba aula XFCE "test -x /usr/bin/xfce4-session"  # --version necesita pantalla gráfica
fi
echo; echo "$((T-F)) de $T herramientas responden."
exit $F
