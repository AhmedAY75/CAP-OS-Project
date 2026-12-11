import QtQuick
import QtQuick.Controls.Basic
import "."

// "Are you sure?" window, used before closing the attendance or deleting a course
Popup {
    id: root
    property string title: ""
    property string message: ""
    property string confirmText: ""
    signal confirmed()

    parent: Overlay.overlay
    anchors.centerIn: parent
    width: 420
    modal: true
    dim: true
    padding: 28
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    enter: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 200 }
            NumberAnimation { property: "scale"; from: 0.9; to: 1; duration: 260; easing.type: Easing.OutBack }
        }
    }
    exit: Transition { NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 150 } }

    Overlay.modal: Rectangle { color: Qt.rgba(0, 0, 0, 0.45) }

    background: Rectangle {
        radius: 22
        color: Theme.surface
        border.width: 1
        border.color: Theme.border
    }

    contentItem: Column {
        spacing: 14
        LayoutMirroring.enabled: Theme.arabic
        LayoutMirroring.childrenInherit: true

        Rectangle {
            width: 52; height: 52; radius: 26
            color: Theme.redSoft
            Icon { anchors.centerIn: parent; name: "x"; size: 24; stroke: 2.4; color: Theme.redText }
        }
        Text {
            width: parent.width
            text: root.title
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: 20
            font.weight: Font.Bold
            wrapMode: Text.WordWrap
        }
        Text {
            width: parent.width
            text: root.message
            color: Theme.sub
            font.family: Theme.font
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }
        Item { width: 1; height: 6 }
        Row {
            spacing: 10
            anchors.right: parent.right
            AppButton { kind: "secondary"; text: Theme.t("Cancel"); onClicked: root.close() }
            AppButton {
                kind: "danger"
                text: root.confirmText
                onClicked: { root.close(); root.confirmed() }
            }
        }
    }
}
