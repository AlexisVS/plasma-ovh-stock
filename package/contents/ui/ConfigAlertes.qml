import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

KCM.SimpleKCM {
    property alias cfg_minutes: minutes.value
    property alias cfg_alerteKs: ks.checked
    property alias cfg_alerteVps: vps.checked
    property alias cfg_alerteSys: sys.checked

    Kirigami.FormLayout {
        QQC2.CheckBox { id: ks; Kirigami.FormData.label: "Me prévenir pour :"; text: "Les Kimsufi" }
        QQC2.CheckBox { id: vps; text: "Les VPS" }
        QQC2.CheckBox { id: sys; text: "Les So you Start" }
        QQC2.SpinBox { id: minutes; Kirigami.FormData.label: "Minutes entre deux vérifications :"; from: 1; to: 60 }
    }
}
