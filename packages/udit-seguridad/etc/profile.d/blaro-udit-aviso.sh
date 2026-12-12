# Envoltorios con el aviso de "solo laboratorio" delante de las herramientas de ataque
case ":$PATH:" in
  *:/usr/lib/blaro-udit/aviso/bin:*) ;;
  *) PATH="/usr/lib/blaro-udit/aviso/bin:$PATH" ;;
esac
export PATH
