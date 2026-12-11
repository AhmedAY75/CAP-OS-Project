import QtQuick
import "."

// The password rules, each one turns green when it is true
Column {
    id: root
    property string password: ""
    property string confirm: ""
    property bool checkId: false        // students: the password cannot be the ID

    readonly property bool longEnough: password.length >= 4
    readonly property bool notId: password !== backend.userId
    readonly property bool same: password !== "" && password === confirm

    spacing: 8

    Repeater {
        model: [
            { text: "At least 4 characters", ok: root.longEnough, show: true },
            { text: "Not your ID", ok: root.notId, show: root.checkId },
            { text: "The two passwords match", ok: root.same, show: true }
        ]
        delegate: Row {
            required property var modelData
            visible: modelData.show
            spacing: 10
            Rectangle {
                width: 20; height: 20; radius: 10
                color: modelData.ok ? Theme.green : Theme.surface2
                border.width: modelData.ok ? 0 : 1
                border.color: Theme.border
                anchors.verticalCenter: parent.verticalCenter
                Behavior on color { ColorAnimation { duration: 200 } }
                Icon {
                    anchors.centerIn: parent
                    name: "check"
                    size: 13
                    stroke: 2.6
                    color: "#FFFFFF"
                    scale: modelData.ok ? 1 : 0
                    Behavior on scale { NumberAnimation { duration: 250; easing.type: Easing.OutBack } }
                }
            }
            Text {
                text: Theme.t(modelData.text)
                color: modelData.ok ? Theme.text : Theme.sub
                font.family: Theme.font
                font.pixelSize: 13
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }
}
