import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

KCM.SimpleKCM {
    id: page
    property alias cfg_fCoeurs: coeurs.value
    property alias cfg_fGhz10: ghz.value
    property alias cfg_fRam: ram.value
    property alias cfg_fHddTo: hdd.value
    property alias cfg_fFlashGo: flash.value
    property alias cfg_fMbits: mbits.value
    property alias cfg_fPrix: prix.value
    property alias cfg_fMasquerRupture: rupture.checked
    property var cfg_fLieux: []

    readonly property var villes: [
        ["bru", "Bruxelles"], ["rbx", "Roubaix"], ["gra", "Gravelines"], ["ams", "Amsterdam"], ["par", "Paris"], ["lim", "Limburg"],
        ["eri", "Erith"], ["sbg", "Strasbourg"], ["zrh", "Zurich"], ["mil", "Milan"], ["prg", "Prague"], ["dln", "Dublin"],
        ["mrs", "Marseille"], ["vie", "Vienne"], ["waw", "Varsovie"], ["sto", "Stockholm"], ["mad", "Madrid"], ["sof", "Sofia"]]

    // 0 veut dire « peu importe ».
    component Minimum: QQC2.SpinBox {
        property string unite: ""
        property real diviseur: 1
        property string prefixe: "Au moins "
        editable: false
        implicitWidth: Kirigami.Units.gridUnit * 13
        textFromValue: v => v === 0 ? "Peu importe" : prefixe + (v / diviseur).toString().replace(".", ",") + " " + unite
    }

    Kirigami.FormLayout {
        Minimum { id: prix; Kirigami.FormData.label: "Prix par mois, options comprises :"; prefixe: "Au plus "; unite: "€ TTC"; to: 500; stepSize: 5 }
        Minimum { id: coeurs; Kirigami.FormData.label: "Processeur :"; unite: "cœurs"; to: 64; stepSize: 2 }
        Minimum { id: ghz; Kirigami.FormData.label: "Fréquence de base :"; unite: "GHz"; diviseur: 10; to: 50; stepSize: 1 }
        Minimum { id: ram; Kirigami.FormData.label: "Mémoire :"; unite: "Go"; to: 512; stepSize: 4 }
        Minimum { id: hdd; Kirigami.FormData.label: "Disques durs (HDD) :"; unite: "To"; to: 100; stepSize: 1 }
        Minimum { id: flash; Kirigami.FormData.label: "SSD ou NVMe :"; unite: "Go"; to: 10000; stepSize: 100 }
        Minimum { id: mbits; Kirigami.FormData.label: "Bande passante :"; unite: "Mbit/s"; to: 10000; stepSize: 100 }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
            wrapMode: Text.Wrap
            font: Kirigami.Theme.smallFont
            opacity: 0.75
            text: "Les capacités s'additionnent, avant tout RAID. Un minimum de fréquence écarte les VPS : OVHcloud ne publie pas la leur."
        }
        GridLayout {
            Kirigami.FormData.label: "Lieux :"
            Kirigami.FormData.labelAlignment: Qt.AlignTop
            columns: 3
            Repeater {
                model: page.villes
                QQC2.CheckBox {
                    required property var modelData
                    text: modelData[1]
                    checked: page.cfg_fLieux.includes(modelData[0])
                    onToggled: {
                        const l = Array.from(page.cfg_fLieux).filter(c => c !== modelData[0])
                        if (checked) l.push(modelData[0])
                        page.cfg_fLieux = l
                    }
                }
            }
        }
        QQC2.Label { font: Kirigami.Theme.smallFont; opacity: 0.75; text: "Aucun lieu coché : toute l'Europe." }
        QQC2.CheckBox { id: rupture; Kirigami.FormData.label: "Affichage :"; text: "Masquer les serveurs en rupture" }
        QQC2.Button {
            icon.name: "edit-clear-all"
            text: "Effacer les filtres"
            onClicked: { for (const s of [prix, coeurs, ghz, ram, hdd, flash, mbits]) s.value = 0; page.cfg_fLieux = []; rupture.checked = false }
        }
    }
}
