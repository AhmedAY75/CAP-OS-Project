import QtQuick
import QtQuick.Effects
import "."

// A message that slides down from the top and hides after a few seconds
Item {
    id: root
    property bool ok: true
    property string message: ""
    property bool showing: false

    width: box.width
    height: box.height
    anchors.horizontalCenter: parent.horizontalCenter
    y: showing ? 20 : -height - 20
    z: 1000
    opacity: showing ? 1 : 0
    Behavior on y { NumberAnimation { duration: 380; easing.type: Easing.OutBack } }
    Behavior on opacity { NumberAnimation { duration: 250 } }

    function show(text, isOk) {
        message = text
        ok = isOk
        showing = true
        timer.restart()
    }

    Timer { id: timer; interval: 2800; onTriggered: root.showing = false }

    MultiEffect {
        source: box
        anchors.fill: box
        shadowEnabled: true
        shadowColor: "#000000"
        shadowOpacity: 0.25
        shadowBlur: 1.0
        shadowVerticalOffset: 6
    }

    Rectangle {
        id: box
        width: row.implicitWidth + 36
        height: 50
        radius: 25
        color: Theme.surface
        border.width: 1
        border.color: Theme.border

        Row {
            id: row
            anchors.centerIn: parent
            spacing: 10
            Rectangle {
                width: 26; height: 26; radius: 13
                color: root.ok ? Theme.greenSoft : Theme.redSoft
                anchors.verticalCenter: parent.verticalCenter
                Icon {
                    anchors.centerIn: parent
                    name: root.ok ? "check" : "x"
                    size: 15
                    stroke: 2.4
                    color: root.ok ? Theme.green : Theme.redText
                }
            }
            Text {
                text: root.message
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 14
                font.weight: Font.DemiBold
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }
}
