import QtQuick
import "."

// A button with hover and press animations.
// kind: "primary" (red), "secondary" (outline), "ghost" (no border), "danger"
Item {
    id: root
    property string text: ""
    property string icon: ""
    property string kind: "primary"
    property bool busy: false
    property real fontSize: 14
    signal clicked()

    implicitWidth: Math.max(row.implicitWidth + 36, 44)
    implicitHeight: 44
    opacity: enabled ? 1 : 0.5

    readonly property bool filled: kind === "primary" || kind === "danger"
    readonly property color mainColor: kind === "danger" ? "#C62828" : Theme.red
    readonly property color textColor: filled ? "#FFFFFF" : (kind === "ghost" ? Theme.sub : Theme.text)

    Rectangle {
        id: bg
        anchors.fill: parent
        radius: 12
        color: {
            if (root.filled) return mouse.containsMouse ? Qt.lighter(root.mainColor, 1.12) : root.mainColor
            if (root.kind === "secondary") return mouse.containsMouse ? Theme.surface2 : Theme.surface
            return mouse.containsMouse ? Theme.surface2 : "transparent"
        }
        border.width: root.kind === "secondary" ? 1 : 0
        border.color: mouse.containsMouse ? Theme.muted : Theme.border
        Behavior on color { ColorAnimation { duration: 160 } }
        scale: mouse.pressed ? 0.97 : 1
        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutQuad } }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8
        scale: bg.scale

        Icon {
            visible: root.icon !== "" && !root.busy
            name: root.icon
            color: root.textColor
            size: 18
            anchors.verticalCenter: parent.verticalCenter
            mirrorInArabic: root.icon === "back" || root.icon === "arrow"
        }

        // Small spinning circle while busy
        Rectangle {
            visible: root.busy
            width: 16; height: 16; radius: 8
            color: "transparent"
            border.width: 2
            border.color: root.textColor
            opacity: 0.8
            anchors.verticalCenter: parent.verticalCenter
            Rectangle { width: 6; height: 6; radius: 3; color: bg.color; x: 10; y: 0 }
            RotationAnimation on rotation { running: root.busy; from: 0; to: 360; duration: 800; loops: Animation.Infinite }
        }

        Text {
            visible: root.text !== ""
            text: root.text
            color: root.textColor
            font.family: Theme.font
            font.pixelSize: root.fontSize
            font.weight: Font.DemiBold
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        enabled: !root.busy
        onClicked: root.clicked()
    }
}
