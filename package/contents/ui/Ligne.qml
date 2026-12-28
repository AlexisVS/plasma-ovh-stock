import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC

PC.ItemDelegate {
    id: ligne
    required property var modelData
    required property var racine
    readonly property bool dispo: modelData.etat === "in"
    readonly property var specs: [
        ["Processeur", modelData.gamme === "vps" ? modelData.cpu + ", fréquence non publiée" : [modelData.cpu, modelData.coeurs].filter(Boolean).join(", ")],
        ["Mémoire", modelData.ramResume],
        ["Disques", modelData.disque ?? enumerer(modelData.disques.filter(d => d.convient))],
        ["Réseau", modelData.reseau],
        ["Lieux", modelData.sites.length ? enumerer(modelData.sites) : "Aucun en Europe pour l'instant"]
    ].filter(s => s[1])

    // ✓ vert : en stock. ? orange : à vérifier. Estompé : rupture. Normal : non communiqué.
    function marque(d) {
        const nom = d.nom.replace(/ /g, "&nbsp;").replace(/&nbsp;\+&nbsp;/g, " +&nbsp;")
        const couleur = c => "<font color='" + c + "'>"
        if (d.etat === "in") return "<b>" + couleur(Kirigami.Theme.positiveTextColor) + "✓&nbsp;" + nom + "</font></b>"
        if (d.etat === "ask" || d.etat === "soon") return couleur(Kirigami.Theme.neutralTextColor) + "?&nbsp;" + nom + "</font>"
        return d.etat === "out" ? couleur(Kirigami.Theme.disabledTextColor) + nom + "</font>" : nom
    }
    function enumerer(liste) { return liste.map(marque).join(" &nbsp;/&nbsp; ") }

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
            Layout.fillWidth: true
            Layout.rightMargin: Kirigami.Units.smallSpacing
            spacing: Kirigami.Units.smallSpacing * 1.5
            PC.Label { text: ligne.modelData.nom; font.bold: true }
            PC.Label { text: ligne.racine.euros(ligne.modelData.prixConfig); opacity: 0.85 }
            Rectangle {
                visible: ligne.modelData.nouveau
                implicitWidth: neuf.implicitWidth + 8
                implicitHeight: neuf.implicitHeight
                radius: 3
                color: Kirigami.Theme.highlightColor
                PC.Label { id: neuf; anchors.centerIn: parent; text: "Nouveau"; color: Kirigami.Theme.highlightedTextColor; font: Kirigami.Theme.smallFont }
            }
            Item { Layout.fillWidth: true }
            PC.Label {
                font: Kirigami.Theme.smallFont
                opacity: 0.8
                text: ({ "in": "En stock", soon: "Bientôt", ask: "À vérifier", unk: "Non communiqué", out: "Rupture" })[ligne.modelData.etat]
            }
            Voyant { etat: ligne.modelData.etat }
        }
        GridLayout {
            Layout.fillWidth: true
            Layout.rightMargin: Kirigami.Units.smallSpacing
            columns: 2
            columnSpacing: Kirigami.Units.largeSpacing
            rowSpacing: 1
            Repeater {
                model: ligne.specs.length * 2
                PC.Label {
                    required property int index
                    readonly property bool valeur: index % 2 === 1
                    text: ligne.specs[Math.floor(index / 2)]?.[index % 2] ?? ""
                    textFormat: valeur ? Text.StyledText : Text.PlainText
                    font: Kirigami.Theme.smallFont
                    opacity: valeur ? 0.95 : 0.6
                    wrapMode: valeur ? Text.Wrap : Text.NoWrap
                    Layout.fillWidth: valeur
                    Layout.alignment: Qt.AlignTop
                }
            }
        }
        RowLayout {
            visible: ligne.dispo
            Layout.rightMargin: Kirigami.Units.smallSpacing
            PC.Label { Layout.fillWidth: true; elide: Text.ElideRight; text: "Le plus proche de Bruxelles : " + (ligne.modelData.villes[0] ?? "") }
            PC.Button { text: "Commander"; icon.name: "internet-services-symbolic"; onClicked: Qt.openUrlExternally(ligne.modelData.url) }
        }
    }
}
