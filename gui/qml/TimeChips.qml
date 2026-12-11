import QtQuick
import "."

// Shows a course time text like "G1: Wed 12:30-2:30 (A312) | G2: ..." as small chips
Flow {
    id: root
    property string times: ""
    property string icon: "clock"
    spacing: 6

    Repeater {
        model: root.times === "" ? [] : root.times.split(" | ")
        delegate: Rectangle {
            required property string modelData
            height: 28
            width: chipRow.implicitWidth + 18
            radius: 9
            color: Theme.surface2
            border.width: 1
            border.color: Theme.border
            Row {
                id: chipRow
                anchors.centerIn: parent
                spacing: 6
                Icon { name: root.icon; size: 13; color: Theme.sub; anchors.verticalCenter: parent.verticalCenter }
                Text {
                    text: modelData
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: 12
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }
}
