import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC

PC.ItemDelegate {
    id: ligne
    required property var modelData
    required property var racine
    required property var villes
    required property int colonne
    readonly property bool dispo: modelData.etat === "in"

    x: Kirigami.Units.smallSpacing
    width: ListView.view.width - Kirigami.Units.smallSpacing - Kirigami.Units.largeSpacing
    leftPadding: Kirigami.Units.largeSpacing
    rightPadding: Kirigami.Units.smallSpacing
    topPadding: Kirigami.Units.smallSpacing * 1.5
    bottomPadding: topPadding
    text: modelData.nom
    Accessible.name: modelData.nom + ", " + racine.phrase(modelData)
    onClicked: racine.ouvert = modelData.id

    background: Rectangle {
        radius: Kirigami.Units.cornerRadius
        color: ligne.dispo ? Qt.alpha(Kirigami.Theme.positiveTextColor, 0.14) : Qt.alpha(Kirigami.Theme.textColor, ligne.hovered ? 0.09 : 0.04)
        border.width: 1
        border.color: ligne.activeFocus ? Kirigami.Theme.highlightColor : ligne.dispo ? Kirigami.Theme.positiveTextColor : Qt.alpha(Kirigami.Theme.textColor, 0.12)
    }
    contentItem: ColumnLayout {
        spacing: Kirigami.Units.smallSpacing
        RowLayout {
            spacing: 0
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                RowLayout {
                    spacing: Kirigami.Units.smallSpacing * 1.5
                    PC.Label { text: ligne.modelData.nom; font.bold: true }
                    PC.Label { text: ligne.racine.euros(ligne.modelData.prix); opacity: 0.85 }
                    Rectangle {
                        visible: ligne.modelData.nouveau
                        implicitWidth: neuf.implicitWidth + 8
                        implicitHeight: neuf.implicitHeight
                        radius: 3
                        color: Kirigami.Theme.highlightColor
                        PC.Label { id: neuf; anchors.centerIn: parent; text: "Nouveau"; color: Kirigami.Theme.highlightedTextColor; font: Kirigami.Theme.smallFont }
                    }
                }
                PC.Label {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    opacity: 0.7
                    font: Kirigami.Theme.smallFont
                    text: ligne.modelData.gamme === "vps"
                        ? ligne.modelData.ram + ", " + ligne.modelData.disque
                        : ligne.modelData.memoires.length ? ligne.modelData.memoires[0].nom + ", " + ligne.modelData.coeurs.split(",")[0] : ligne.modelData.cpu
                }
            }
            Repeater {
                model: ligne.villes
                Item {
                    required property var modelData
                    Layout.preferredWidth: ligne.colonne
                    Layout.preferredHeight: v.implicitHeight
                    Voyant { id: v; anchors.centerIn: parent; etat: ligne.modelData.lieux[parent.modelData[0]] ?? (ligne.modelData.etat === "out" ? "out" : "") }
                }
            }
        }
        RowLayout {
            visible: ligne.dispo
            Layout.rightMargin: Kirigami.Units.smallSpacing
            PC.Label { Layout.fillWidth: true; elide: Text.ElideRight; text: "En stock à " + ligne.modelData.villes.join(", ") }
            PC.Button { text: "Commander"; icon.name: "internet-services-symbolic"; onClicked: Qt.openUrlExternally(ligne.modelData.url) }
        }
    }
}
