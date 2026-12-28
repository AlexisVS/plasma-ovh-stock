import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: icone
    property int nombre: 0
    property bool erreur: false

    Kirigami.Icon {
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height)
        height: width
        source: Qt.resolvedUrl("../icons/serveur.svg")
        isMask: true
        color: Kirigami.Theme.textColor
        opacity: icone.nombre > 0 ? 1 : 0.7

        Rectangle {
            anchors { right: parent.right; bottom: parent.bottom }
            visible: icone.nombre > 0 && !icone.erreur
            height: Math.max(parent.height * 0.5, 10)
            width: Math.max(height, chiffre.implicitWidth + 5)
            radius: height / 2
            color: Kirigami.Theme.positiveTextColor
            Text {
                id: chiffre
                anchors.centerIn: parent
                text: icone.nombre
                color: "white"
                font.pixelSize: parent.height * 0.75
                font.bold: true
            }
        }
        Kirigami.Icon {
            anchors { right: parent.right; bottom: parent.bottom }
            visible: icone.erreur
            width: Math.max(parent.width * 0.5, 10)
            height: width
            source: "emblem-warning"
        }
    }
}
