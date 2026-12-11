import QtQuick
import QtQuick.Controls.Basic
import "."

// A text box with a label above it and an icon inside it
Column {
    id: root
    property string label: ""
    property string icon: ""
    property string placeholder: ""
    property bool password: false
    property alias text: field.text
    property alias field: field
    property alias validator: field.validator
    property alias maximumLength: field.maximumLength
    signal accepted()

    spacing: 6
    width: 300

    function focusField() { field.forceActiveFocus() }

    Text {
        visible: root.label !== ""
        text: root.label
        color: Theme.sub
        font.family: Theme.font
        font.pixelSize: 13
        font.weight: Font.DemiBold
        width: parent.width
    }

    TextField {
        id: field
        width: parent.width
        height: 48
        // The icon is on the left (on the right in Arabic), the eye on the other side
        readonly property real startPad: root.icon !== "" ? 44 : 14
        readonly property real endPad: root.password ? 44 : 14
        leftPadding: Theme.arabic ? endPad : startPad
        rightPadding: Theme.arabic ? startPad : endPad
        font.family: Theme.font
        font.pixelSize: 15
        color: Theme.text
        placeholderText: root.placeholder
        placeholderTextColor: Theme.muted
        selectionColor: Theme.red
        selectedTextColor: "#FFFFFF"
        echoMode: root.password && !eye.shown ? TextInput.Password : TextInput.Normal
        onAccepted: root.accepted()

        background: Rectangle {
            radius: 12
            color: Theme.surface2
            border.width: field.activeFocus ? 2 : 1
            border.color: field.activeFocus ? Theme.red : (hover.hovered ? Theme.muted : Theme.border)
            Behavior on border.color { ColorAnimation { duration: 150 } }
            HoverHandler { id: hover }
        }

        Icon {
            visible: root.icon !== ""
            name: root.icon
            color: field.activeFocus ? Theme.red : Theme.muted
            size: 18
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 14
        }

        // Show / hide the password
        Item {
            id: eye
            property bool shown: false
            visible: root.password
            width: 40; height: 40
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: 4
            Icon {
                anchors.centerIn: parent
                name: "eye"
                size: 18
                color: eye.shown ? Theme.red : Theme.muted
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: eye.shown = !eye.shown
            }
        }
    }
}
