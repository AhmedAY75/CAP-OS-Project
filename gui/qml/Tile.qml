import QtQuick
import QtQuick.Effects
import "."

// One big button on the home screen. It rises when the mouse is over it.
Item {
    id: root
    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property bool accent: false
    property int order: 0          // used to show the tiles one after another
    signal clicked()

    height: 188

    // Entrance animation
    opacity: 0
    Component.onCompleted: appear.start()
    SequentialAnimation {
        id: appear
        PauseAnimation { duration: 80 + root.order * 70 }
        ParallelAnimation {
            NumberAnimation { target: root; property: "opacity"; to: 1; duration: 420; easing.type: Easing.OutCubic }
            NumberAnimation { target: lift; property: "y"; from: 26; to: 0; duration: 520; easing.type: Easing.OutCubic }
        }
    }

    Item {
        id: lift
        width: parent.width
        height: parent.height
        property real hoverLift: mouse.containsMouse ? -6 : 0
        Behavior on hoverLift { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        transform: Translate { y: lift.hoverLift }

        MultiEffect {
            source: bg
            anchors.fill: bg
            shadowEnabled: true
            shadowColor: root.accent ? Theme.red : Theme.shadow
            shadowOpacity: mouse.containsMouse ? (root.accent ? 0.45 : Theme.shadowOpacity * 2.2) : (root.accent ? 0.28 : Theme.shadowOpacity)
            shadowBlur: 1.0
            shadowVerticalOffset: mouse.containsMouse ? 14 : 6
            blurMax: 40
            Behavior on shadowOpacity { NumberAnimation { duration: 220 } }
            Behavior on shadowVerticalOffset { NumberAnimation { duration: 220 } }
        }

        Rectangle {
            id: bg
            anchors.fill: parent
            radius: 22
            color: root.accent ? Theme.red : Theme.surface
            border.width: root.accent ? 0 : 1
            border.color: mouse.containsMouse ? Theme.red : Theme.border
            Behavior on border.color { ColorAnimation { duration: 200 } }
            Behavior on color { ColorAnimation { duration: 250 } }
        }

        // A soft circle in the corner for the red tile
        Item {
            anchors.fill: bg
            clip: true
            visible: root.accent
            Rectangle {
                width: 180; height: 180; radius: 90
                color: "#FFFFFF"
                opacity: mouse.containsMouse ? 0.12 : 0.07
                x: parent.width - 215
                y: -70
                Behavior on opacity { NumberAnimation { duration: 250 } }
            }
        }

        Rectangle {
            id: iconBox
            width: 54; height: 54; radius: 16
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.margins: 24
            color: root.accent ? Qt.rgba(1, 1, 1, 0.18) : Theme.redSoft
            Icon {
                anchors.centerIn: parent
                name: root.icon
                size: 26
                stroke: 2
                color: root.accent ? "#FFFFFF" : Theme.redText
                scale: mouse.containsMouse ? 1.12 : 1
                Behavior on scale { NumberAnimation { duration: 250; easing.type: Easing.OutBack } }
            }
        }

        Icon {
            name: "arrow"
            size: 20
            mirrorInArabic: true
            color: root.accent ? "#FFFFFF" : Theme.muted
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 28
            opacity: mouse.containsMouse ? 1 : 0.5
            anchors.rightMargin: mouse.containsMouse ? 22 : 28
            Behavior on anchors.rightMargin { NumberAnimation { duration: 220 } }
            Behavior on opacity { NumberAnimation { duration: 220 } }
        }

        Column {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 24
            spacing: 4
            Text {
                width: parent.width
                text: root.title
                color: root.accent ? "#FFFFFF" : Theme.text
                font.family: Theme.font
                font.pixelSize: 19
                font.weight: Font.Bold
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: root.subtitle
                color: root.accent ? Qt.rgba(1, 1, 1, 0.82) : Theme.sub
                font.family: Theme.font
                font.pixelSize: 13
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clicked()
        }
    }
}
