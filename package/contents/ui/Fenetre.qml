import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid

PlasmaExtras.Representation {
    id: fenetre
    required property var racine
    readonly property var gammes: [{ id: "ks", nom: "Kimsufi" }, { id: "vps", nom: "VPS" }, { id: "sys", nom: "So you Start" }]
    readonly property string gamme: gammes[onglets.currentIndex].id
    readonly property var villes: gamme === "vps"
        ? [["bru", "Bruxelles"], ["rbx", "Roubaix"], ["gra", "Gravelines"], ["lim", "Limburg"], ["sbg", "Strasbourg"], ["mil", "Milan"], ["waw", "Varsovie"]]
        : [["rbx", "Roubaix"], ["gra", "Gravelines"], ["lim", "Limburg"], ["eri", "Erith"], ["sbg", "Strasbourg"], ["waw", "Varsovie"]]
    readonly property var visibles: {
        const rang = { "in": 0, soon: 1, ask: 2, unk: 3, out: 4 }
        return racine.modeles.filter(m => m.gamme === gamme)
            .sort((a, b) => rang[a.etat] - rang[b.etat] || b.nouveau - a.nouveau || a.prix - b.prix)
    }
    readonly property var fiche: racine.modeles.find(m => m.id === racine.ouvert) ?? null
    // Garde le dernier modèle le temps que la fiche se ferme.
    property var derniere: null
    onFicheChanged: if (fiche) derniere = fiche
    readonly property int colonne: Kirigami.Units.gridUnit * 2

    Layout.minimumWidth: Kirigami.Units.gridUnit * 25
    Layout.minimumHeight: Kirigami.Units.gridUnit * 20
    Layout.preferredWidth: Kirigami.Units.gridUnit * 27
    Layout.preferredHeight: Kirigami.Units.gridUnit * 34

    header: PlasmaExtras.PlasmoidHeading {
        contentItem: RowLayout {
            spacing: Kirigami.Units.smallSpacing
            PC.ToolButton {
                visible: fenetre.fiche !== null
                icon.name: "go-previous-symbolic"
                display: PC.AbstractButton.IconOnly
                text: "Retour à la liste"
                onClicked: fenetre.racine.ouvert = ""
            }
            PC.TabBar {
                id: onglets
                visible: fenetre.fiche === null
                Layout.fillWidth: true
                currentIndex: Math.min(2, Plasmoid.configuration.onglet)
                onCurrentIndexChanged: Plasmoid.configuration.onglet = currentIndex
                Repeater {
                    model: fenetre.gammes
                    PC.TabButton {
                        required property var modelData
                        readonly property int nb: fenetre.racine.enStock.filter(m => m.gamme === modelData.id).length
                        text: modelData.nom + (nb ? " (" + nb + ")" : "")
                    }
                }
            }
            PlasmaExtras.Heading {
                visible: fenetre.fiche !== null
                Layout.fillWidth: true
                level: 3
                text: fenetre.fiche?.nom ?? ""
            }
            PC.ToolButton {
                visible: fenetre.fiche !== null
                readonly property bool actif: fenetre.fiche !== null && fenetre.racine.surveille(fenetre.fiche)
                icon.name: actif ? "notifications-symbolic" : "notifications-disabled-symbolic"
                display: PC.AbstractButton.IconOnly
                enabled: fenetre.fiche !== null && !!fenetre.racine.gammeSuivie(fenetre.fiche)
                text: actif ? "Ne plus me prévenir pour ce modèle" : "Me prévenir pour ce modèle"
                onClicked: fenetre.racine.basculerAlerte(fenetre.fiche)
                PC.ToolTip.text: text
                PC.ToolTip.visible: hovered
            }
            PC.ToolButton {
                icon.name: "view-refresh-symbolic"
                display: PC.AbstractButton.IconOnly
                enabled: !fenetre.racine.occupe
                text: "Vérifier maintenant"
                onClicked: fenetre.racine.verifier()
                PC.ToolTip.text: text
                PC.ToolTip.visible: hovered
            }
        }
    }

    footer: PlasmaExtras.PlasmoidHeading {
        position: PlasmaExtras.PlasmoidHeading.Footer
        contentItem: PC.Label {
            leftPadding: Kirigami.Units.smallSpacing
            font: Kirigami.Theme.smallFont
            opacity: 0.75
            text: fenetre.racine.date === 0 ? "Première vérification en cours"
                : "Vérifié à " + fenetre.racine.heure(fenetre.racine.date) + ". Prix TTC par mois, Europe seulement."
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Kirigami.InlineMessage {
            Layout.fillWidth: true
            Layout.margins: Kirigami.Units.smallSpacing
            visible: fenetre.racine.erreur !== ""
            type: Kirigami.MessageType.Warning
            text: "OVHcloud ne répond pas. " + (fenetre.racine.date ? "Le stock affiché date de " + fenetre.racine.heure(fenetre.racine.date) + "." : "Nouvel essai dans une minute.")
        }

        // Noms des datacenters, du plus proche au plus loin de Bruxelles.
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: Kirigami.Units.gridUnit * 4.2
            visible: fenetre.fiche === null && fenetre.visibles.length > 0
            Row {
                anchors { right: parent.right; bottom: parent.bottom; rightMargin: parent.width - liste.width + Kirigami.Units.largeSpacing + Kirigami.Units.smallSpacing }
                Repeater {
                    model: fenetre.villes
                    Item {
                        required property var modelData
                        required property int index
                        width: fenetre.colonne
                        height: Kirigami.Units.gridUnit * 4
                        PC.Label {
                            x: parent.width / 2
                            y: parent.height - height
                            transformOrigin: Item.BottomLeft
                            rotation: -58
                            text: parent.modelData[1]
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                            font.bold: parent.index === 0
                            opacity: parent.index === 0 ? 1 : 0.75
                        }
                    }
                }
            }
        }

        PC.ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: fenetre.fiche === null
            opacity: fenetre.racine.erreur ? 0.55 : 1
            contentItem: ListView {
                id: liste
                clip: true
                model: fenetre.visibles
                spacing: Kirigami.Units.smallSpacing
                topMargin: Kirigami.Units.smallSpacing
                bottomMargin: Kirigami.Units.smallSpacing
                delegate: Ligne { racine: fenetre.racine; villes: fenetre.villes; colonne: fenetre.colonne }
                PlasmaExtras.PlaceholderMessage {
                    anchors.centerIn: parent
                    width: parent.width - Kirigami.Units.gridUnit * 4
                    visible: liste.count === 0
                    iconName: "network-server"
                    text: fenetre.racine.date ? "Aucun modèle dans cette gamme" : "Lecture du catalogue"
                }
            }
        }

        Loader {
            Layout.fillWidth: true
            Layout.fillHeight: true
            active: fenetre.fiche !== null && fenetre.derniere !== null
            visible: active
            sourceComponent: Fiche { racine: fenetre.racine; modele: fenetre.derniere }
        }
    }
}
