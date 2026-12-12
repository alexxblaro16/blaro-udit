/* Presentación que se ve mientras se instala Blaro-UDIT */
import QtQuick 2.0;
import calamares.slideshow 1.0;

Presentation {
    id: presentation
    function nextSlide() { presentation.goToNextSlide(); }
    Timer { interval: 9000; running: presentation.activatedInCalamares; repeat: true; onTriggered: nextSlide() }

    Slide {
        Rectangle { anchors.fill: parent; color: "#0f1724" }
        Image { source: "bienvenida.png"; width: parent.width * 0.8; fillMode: Image.PreserveAspectFit; anchors.centerIn: parent }
    }
    Slide {
        Rectangle { anchors.fill: parent; color: "#0f1724" }
        Text { anchors.centerIn: parent; width: parent.width * 0.8; wrapMode: Text.WordWrap; color: "#e6edf5"; font.pixelSize: 22; horizontalAlignment: Text.AlignHCenter
               text: "<b style='color:#f5b301'>El cerebro del robot</b><br><br>ROS 2 Jazzy listo en cada terminal.<br>Prueba: <i>ros2 run demo_nodes_cpp talker</i><br>y <i>blaro-robot-check</i>." }
    }
    Slide {
        Rectangle { anchors.fill: parent; color: "#0f1724" }
        Text { anchors.centerIn: parent; width: parent.width * 0.8; wrapMode: Text.WordWrap; color: "#e6edf5"; font.pixelSize: 22; horizontalAlignment: Text.AlignHCenter
               text: "<b style='color:#22d3ee'>Perfiles por asignatura</b><br><br>Robot · Redes · Seguridad · Aula<br>Añade los que necesites con <i>blaro-perfil</i>." }
    }
    Slide {
        Rectangle { anchors.fill: parent; color: "#0f1724" }
        Text { anchors.centerIn: parent; width: parent.width * 0.8; wrapMode: Text.WordWrap; color: "#e6edf5"; font.pixelSize: 22; horizontalAlignment: Text.AlignHCenter
               text: "<b style='color:#f5b301'>Siempre al día</b><br><br><i>sudo apt update && sudo apt upgrade</i><br>trae las nuevas versiones de Blaro-UDIT." }
    }
}
