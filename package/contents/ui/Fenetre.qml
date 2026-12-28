import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid

PlasmaExtras.Representation {
    id: fenetre
    required property var racine
    readonly property var gammes: [{ id: "", nom: "Tous" }, { id: "ks", nom: "Kimsufi" }, { id: "vps", nom: "VPS" }, { id: "sys", nom: "So you Start" }]
    readonly property string gamme: gammes[onglets.currentIndex].id
    readonly property var visibles: {
        const rang = { "in": 0, soon: 1, ask: 2, unk: 3, out: 4 }
        return racine.retenus.filter(m => (!gamme || m.gamme === gamme) && !(Plasmoid.configuration.fMasquerRupture && m.etat === "out"))
            .sort((a, b) => rang[a.etat] - rang[b.etat] || b.nouveau - a.nouveau || a.prixConfig - b.prixConfig)
    }
    readonly property var fiche: racine.modeles.find(m => m.id === racine.ouvert) ?? null
    // Garde le dernier modèle le temps que la fiche se ferme.
    property var derniere: null
    onFicheChanged: if (fiche) derniere = fiche

    Layout.minimumWidth: Kirigami.Units.gridUnit * 27
    Layout.minimumHeight: Kirigami.Units.gridUnit * 20
    Layout.preferredWidth: Kirigami.Units.gridUnit * 33
    Layout.preferredHeight: Kirigami.Units.gridUnit * 42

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
                currentIndex: Math.min(3, Plasmoid.configuration.filtre)
                onCurrentIndexChanged: Plasmoid.configuration.filtre = currentIndex
                Repeater {
                    model: fenetre.gammes
                    PC.TabButton {
                        required property var modelData
                        readonly property int nb: fenetre.racine.enStock.filter(m => !modelData.id || m.gamme === modelData.id).length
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
                visible: fenetre.fiche === null
                icon.name: "view-filter-symbolic"
                display: PC.AbstractButton.IconOnly
                checked: fenetre.racine.filtreActif
                text: "Filtres"
                onClicked: Plasmoid.internalAction("configure").trigger()
                PC.ToolTip.text: fenetre.racine.filtreActif ? "Filtres actifs" : text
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
                : "Vérifié à " + fenetre.racine.heure(fenetre.racine.date) + ". " + (fenetre.racine.filtreActif ? fenetre.racine.retenus.length + " modèles sur " + fenetre.racine.modeles.length + ". " : "") + "Prix TTC par mois. ✓ en stock, ? à vérifier, estompé : rupture."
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
                delegate: Ligne { racine: fenetre.racine }
                PlasmaExtras.PlaceholderMessage {
                    anchors.centerIn: parent
                    width: parent.width - Kirigami.Units.gridUnit * 4
                    visible: liste.count === 0
                    iconName: "network-server"
                    text: fenetre.racine.date ? (fenetre.racine.filtreActif || Plasmoid.configuration.fMasquerRupture ? "Aucun serveur ne correspond à tes filtres" : "Aucun modèle dans cette gamme") : "Lecture du catalogue"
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
