import QtQuick
import org.kde.kirigami as Kirigami

// Une forme par état, pour ne pas dépendre de la couleur seule.
Item {
    id: voyant
    property string etat: ""
    readonly property bool plein: etat === "in"
    readonly property bool anneau: etat === "ask" || etat === "soon" || etat === "unk"
    readonly property color teinte: etat === "unk" ? Qt.alpha(Kirigami.Theme.textColor, 0.35) : Kirigami.Theme.neutralTextColor
    implicitWidth: Kirigami.Units.iconSizes.small + 2
    implicitHeight: implicitWidth

    Rectangle {
        anchors.fill: parent
        visible: voyant.plein || voyant.anneau
        radius: width / 2
        color: voyant.plein ? Kirigami.Theme.positiveTextColor : "transparent"
        border.width: !voyant.anneau || voyant.etat === "unk" ? 0 : 1.5
        border.color: voyant.teinte
        Kirigami.Icon {
            anchors.fill: parent
            anchors.margins: 2
            visible: voyant.plein
            source: "checkmark-symbolic"
            isMask: true
            color: "white"
        }
        Text {
            anchors.centerIn: parent
            visible: voyant.anneau
            text: voyant.etat === "soon" ? "…" : "?"
            color: voyant.teinte
            font.pixelSize: parent.height * 0.66
            font.bold: true
        }
    }
    Rectangle {
        anchors.centerIn: parent
        visible: voyant.etat === "out"
        width: parent.width / 2
        height: 2
        radius: 1
        color: Kirigami.Theme.textColor
        opacity: 0.4
    }
}
