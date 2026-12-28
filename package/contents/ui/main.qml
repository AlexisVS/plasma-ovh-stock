import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.notification
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    property var modeles: []
    property string erreur: ""
    property int date: 0
    property bool occupe: false
    property string ouvert: ""

    readonly property var retenus: modeles.filter(m => m.correspond)
    readonly property var enStock: retenus.filter(m => m.etat === "in")
    readonly property string filtre: {
        const c = Plasmoid.configuration
        return JSON.stringify({ coeurs: c.fCoeurs, ghz: c.fGhz10 / 10, ram: c.fRam, hdd: c.fHddTo * 1000, flash: c.fFlashGo,
                                mbits: c.fMbits, prix: c.fPrix, lieux: Array.from(c.fLieux) })
    }
    readonly property bool filtreActif: { const f = JSON.parse(filtre); return Object.keys(f).some(k => k === "lieux" ? f[k].length > 0 : f[k] > 0) }
    property bool aRefaire: false
    onFiltreChanged: pause.restart()
    readonly property int suivis: enStock.filter(m => surveille(m)).length

    function surveille(m) {
        const c = Plasmoid.configuration
        const gamme = { ks: c.alerteKs, vps: c.alerteVps, sys: c.alerteSys }[m.gamme]
        return gamme && m.correspond && !c.muets.includes(m.id)
    }
    function basculerAlerte(m) {
        const muets = Array.from(Plasmoid.configuration.muets)
        const i = muets.indexOf(m.id)
        if (i < 0) muets.push(m.id); else muets.splice(i, 1)
        Plasmoid.configuration.muets = muets
    }
    function euros(x) { return x.toFixed(2).replace(".", ",") + " €" }
    function heure(s) { return Qt.formatTime(new Date(s * 1000), "HH:mm") }
    function phrase(m) {
        const prix = euros(m.prixConfig) + " TTC par mois"
        if (!m.correspond) return "Il ne correspond pas à tes filtres. À partir de " + euros(m.prix) + " TTC par mois."
        if (m.etat === "in") return "En stock à " + m.villes.join(", ") + ". " + prix + "."
        return (m.etat === "soon" ? "Annoncé pour bientôt. " : m.etat === "ask" ? "Stock à vérifier. " : m.etat === "unk" ? "Stock non communiqué. " : "Pas encore en stock. ") + prix + "."
    }

    function verifier() {
        if (occupe) { aRefaire = true; return }
        occupe = true
        aRefaire = false
        garde.restart()
        lecteur.enCours = lecteur.commande + " '" + filtre + "'"
        lecteur.connectSource(lecteur.enCours)
    }
    function recevoir(texte) {
        let r
        try { r = JSON.parse(texte) } catch (e) { erreur = "Réponse illisible"; return }
        erreur = r.erreur
        date = r.date
        // Ne pas redessiner la liste, ni perdre le défilement, si rien n'a changé.
        if (JSON.stringify(r.modeles) !== JSON.stringify(modeles)) modeles = r.modeles
        alerter(r.evenements)
    }
    function alerter(evenements) {
        const liste = evenements.map(e => ({ type: e.type, m: modeles.find(m => m.id === e.id) }))
                                .filter(e => e.m && (e.type === "nouveau" ? gammeSuivie(e.m) : surveille(e.m)))
        if (liste.length > 3) {
            notifier(liste.length + " serveurs OVHcloud à voir", liste.map(e => e.m.nom).join(", "), "")
            return
        }
        for (const e of liste)
            notifier(e.type === "nouveau" ? "Nouveau modèle : " + e.m.nom : e.m.nom + " en stock", phrase(e.m), e.m.url)
    }
    function gammeSuivie(m) {
        const c = Plasmoid.configuration
        return { ks: c.alerteKs, vps: c.alerteVps, sys: c.alerteSys }[m.gamme]
    }
    function notifier(titre, texte, url) {
        modeleNotif.createObject(root, { title: titre, text: texte, lien: url }).sendEvent()
    }

    Plasmoid.icon: "network-server"
    Plasmoid.status: suivis > 0 || erreur ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.PassiveStatus
    toolTipMainText: "Stock OVHcloud"
    toolTipSubText: erreur ? "OVHcloud ne répond pas"
        : enStock.length ? "En stock : " + enStock.map(m => m.nom).join(", ") : "Aucun serveur en stock en Europe"

    compactRepresentation: MouseArea {
        activeFocusOnTab: true
        Accessible.name: root.toolTipMainText
        Accessible.description: root.toolTipSubText
        Accessible.role: Accessible.Button
        onClicked: root.expanded = !root.expanded
        Icone { anchors.fill: parent; nombre: root.suivis; erreur: root.erreur !== "" }
    }
    fullRepresentation: Fenetre { racine: root }

    P5Support.DataSource {
        id: lecteur
        readonly property string commande: "python3 '" + decodeURIComponent(Qt.resolvedUrl("../code/stock.py").toString().replace("file://", "")).replace(/'/g, "'\\''") + "'"
        property string enCours: ""
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source)
            garde.stop()
            root.occupe = false
            if (data["exit code"] === 0) root.recevoir(data.stdout)
            else root.erreur = "Le lecteur de stock a échoué"
            if (root.aRefaire) root.verifier()
        }
    }
    // Filet de sécurité si le lecteur ne rend jamais la main.
    Timer {
        id: garde
        interval: 120000
        onTriggered: { lecteur.disconnectSource(lecteur.enCours); root.occupe = false; root.erreur = "Pas de réponse" }
    }
    Timer {
        interval: Math.max(1, Plasmoid.configuration.minutes) * 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.verifier()
    }
    Timer { id: pause; interval: 400; onTriggered: root.verifier() }
    Component {
        id: modeleNotif
        Notification {
            id: notif
            property string lien: ""
            componentName: "plasma_workspace"
            eventId: "notification"
            iconName: "network-server"
            flags: Notification.Persistent
            autoDelete: true
            actions: [
                NotificationAction {
                    label: notif.lien ? "Voir chez OVHcloud" : "Voir le stock"
                    onActivated: notif.lien ? Qt.openUrlExternally(notif.lien) : root.expanded = true
                }
            ]
        }
    }
}
