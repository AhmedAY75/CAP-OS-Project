import QtQuick
import "."

// A small card with a number that counts up and a label
Card {
    id: root
    property string icon: ""
    property string label: ""
    property real value: 0
    property string suffix: ""
    padding: 20
    height: 96

    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: 16
        Rectangle {
            width: 50; height: 50; radius: 15
            color: Theme.redSoft
            anchors.verticalCenter: parent.verticalCenter
            Icon { anchors.centerIn: parent; name: root.icon; size: 24; color: Theme.redText }
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            CountText {
                value: root.value
                suffix: root.suffix
                font.pixelSize: 28
                font.weight: Font.Bold
            }
            Text {
                text: root.label
                color: Theme.sub
                font.family: Theme.font
                font.pixelSize: 13
            }
        }
    }
}
