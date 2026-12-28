import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC

ColumnLayout {
    id: fiche
    required property var racine
    required property var modele
    property var choix: ({})
    property var extras: ({})

    readonly property var specs: [
        ["Processeur", modele.cpu], ["", modele.coeurs], ["Mémoire", modele.ram ? modele.ramResume : ""],
        ["Disque", modele.disque ?? ""], ["Réseau", modele.reseau],
        ["Stock", modele.etat === "in" ? modele.villes.join(", ") : ({ soon: "Bientôt", ask: "À vérifier chez OVHcloud", unk: "Non communiqué", out: "En rupture en Europe" })[modele.etat]]
    ].filter(s => s[1])
    readonly property var groupes: [
        { titre: "Disques", cle: "disques" }, { titre: "Mémoire", cle: "memoires" }, { titre: "Sauvegarde automatique", cle: "sauvegardes" }
    ].filter(g => (modele[g.cle] ?? []).length > 0)
    readonly property real total: {
        let t = modele.prix
        for (const g of groupes) t += modele[g.cle]?.[indexDe(g.cle)]?.prix ?? 0
        for (const e of modele.extras ?? []) if (extras[e.code]) t += e.prix
        return t
    }
    function indexDe(cle) {
        return choix[cle] ?? Math.max(0, premier(modele[cle] ?? []))
    }
    // L'option par défaut, ou la première qui répond aux filtres.
    function premier(options) {
        const i = options.findIndex(o => o.defaut && o.convient !== false)
        return i >= 0 ? i : options.findIndex(o => o.convient !== false)
    }
    spacing: 0

    component Titre: PC.Label { opacity: 0.7; topPadding: Kirigami.Units.largeSpacing; leftPadding: Kirigami.Units.largeSpacing }
    component Prix: PC.Label {
        property var option
        Layout.preferredWidth: Kirigami.Units.gridUnit * 4.5
        horizontalAlignment: Text.AlignRight
        text: option.prix > 0 ? "+ " + fiche.racine.euros(option.prix) : "inclus"
    }

    PC.ScrollView {
        id: vue
        Layout.fillWidth: true
        Layout.fillHeight: true
        contentWidth: availableWidth
        PC.ScrollBar.horizontal.policy: PC.ScrollBar.AlwaysOff
        ColumnLayout {
            width: vue.availableWidth
            spacing: 0
            GridLayout {
                columns: 2
                columnSpacing: Kirigami.Units.gridUnit
                rowSpacing: Kirigami.Units.smallSpacing
                Layout.margins: Kirigami.Units.largeSpacing
                Repeater {
                    model: fiche.specs.length * 2
                    PC.Label {
                        required property int index
                        readonly property bool valeur: index % 2 === 1
                        text: fiche.specs[Math.floor(index / 2)]?.[index % 2] ?? ""
                        opacity: valeur ? 1 : 0.7
                        Layout.fillWidth: valeur
                        wrapMode: valeur ? Text.Wrap : Text.NoWrap
                    }
                }
            }
            Repeater {
                model: fiche.groupes
                ColumnLayout {
                    id: groupe
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: 0
                    Titre { text: groupe.modelData.titre }
                    Repeater {
                        model: fiche.modele[groupe.modelData.cle]
                        RowLayout {
                            id: opt
                            required property var modelData
                            required property int index
                            Layout.fillWidth: true
                            Layout.leftMargin: Kirigami.Units.largeSpacing
                            Layout.rightMargin: Kirigami.Units.largeSpacing
                            PC.RadioButton {
                                Layout.fillWidth: true
                                autoExclusive: false
                                text: opt.modelData.nom
                                checked: fiche.indexDe(groupe.modelData.cle) === opt.index
                                onClicked: {
                                    fiche.choix = Object.assign({}, fiche.choix, { [groupe.modelData.cle]: opt.index })
                                    checked = Qt.binding(() => fiche.indexDe(groupe.modelData.cle) === opt.index)
                                }
                            }
                            PC.Label {
                                visible: !!opt.modelData.etat
                                font: Kirigami.Theme.smallFont
                                text: ({ "in": "En stock", ask: "À vérifier", soon: "Bientôt", unk: "Non communiqué", out: "Rupture" })[opt.modelData.etat] ?? ""
                                color: opt.modelData.etat === "in" ? Kirigami.Theme.positiveTextColor : ["out", "unk"].includes(opt.modelData.etat) ? Kirigami.Theme.disabledTextColor : Kirigami.Theme.neutralTextColor
                            }
                            Prix { option: opt.modelData }
                        }
                    }
                }
            }
            Titre { text: "Autres options"; visible: (fiche.modele.extras ?? []).length > 0 }
            Repeater {
                model: fiche.modele.extras ?? []
                RowLayout {
                    id: ext
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.leftMargin: Kirigami.Units.largeSpacing
                    Layout.rightMargin: Kirigami.Units.largeSpacing
                    PC.CheckBox {
                        Layout.fillWidth: true
                        text: ext.modelData.nom
                        checked: !!fiche.extras[ext.modelData.code]
                        onClicked: fiche.extras = Object.assign({}, fiche.extras, { [ext.modelData.code]: checked })
                    }
                    Prix { option: ext.modelData }
                }
            }
            Item { Layout.preferredHeight: Kirigami.Units.largeSpacing }
        }
    }
    Kirigami.Separator { Layout.fillWidth: true }
    RowLayout {
        Layout.fillWidth: true
        Layout.margins: Kirigami.Units.largeSpacing
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            PC.Label { Layout.fillWidth: true; text: fiche.racine.euros(fiche.total) + " TTC par mois"; font.bold: true }
            PC.Label {
                font: Kirigami.Theme.smallFont
                opacity: 0.7
                text: fiche.modele.installation > 0 ? "Puis " + fiche.racine.euros(fiche.modele.installation) + " d'installation, une fois" : "Sans frais d'installation"
            }
        }
        PC.Button {
            text: fiche.modele.etat === "in" ? "Commander" : "Voir chez OVHcloud"
            icon.name: "internet-services-symbolic"
            onClicked: Qt.openUrlExternally(fiche.modele.url)
        }
    }
}
