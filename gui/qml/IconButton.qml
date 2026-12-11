import QtQuick
import QtQuick.Controls.Basic
import "."

// A small round button with only an icon (dark mode, language, remove, ...)
Item {
    id: root
    property string icon: ""
    property string label: ""          // small text next to the icon (e.g. "ع")
    property string tip: ""
    property color iconColor: Theme.sub
    property color hoverColor: Theme.red
    property real size: 40
    signal clicked()

    width: label !== "" ? size + labelText.implicitWidth + 6 : size
    height: size

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: mouse.containsMouse ? Theme.surface2 : "transparent"
        border.width: 1
        border.color: mouse.containsMouse ? Theme.border : "transparent"
        Behavior on color { ColorAnimation { duration: 150 } }
        scale: mouse.pressed ? 0.92 : 1
        Behavior on scale { NumberAnimation { duration: 100 } }
    }

    Row {
        anchors.centerIn: parent
        spacing: 6
        Icon {
            id: ic
            name: root.icon
            size: root.size * 0.48
            color: mouse.containsMouse ? root.hoverColor : root.iconColor
            anchors.verticalCenter: parent.verticalCenter
            rotation: mouse.containsMouse && (root.icon === "sun" || root.icon === "globe") ? 25 : 0
            Behavior on rotation { NumberAnimation { duration: 300; easing.type: Easing.OutBack } }
        }
        Text {
            id: labelText
            visible: root.label !== ""
            text: root.label
            color: ic.color
            font.family: Theme.font
            font.pixelSize: 13
            font.weight: Font.DemiBold
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    ToolTip.visible: tip !== "" && mouse.containsMouse
    ToolTip.text: tip
    ToolTip.delay: 500
}
