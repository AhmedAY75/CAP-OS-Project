import QtQuick
import QtQuick.Controls.Basic
import "."

// Every inner page: a back button, a title, and the page content below
Item {
    id: root
    property string title: ""
    property string subtitle: ""
    property string icon: ""
    default property alias content: body.data
    property alias body: body

    // Content is centered and not wider than 1100 pixels
    readonly property real contentWidth: Math.min(width - 64, 1100)

    Item {
        id: header
        width: root.contentWidth
        height: 72
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 24

        Row {
            spacing: 16
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left

            Rectangle {
                width: 44; height: 44; radius: 14
                color: backMouse.containsMouse ? Theme.redSoft : Theme.surface
                border.width: 1
                border.color: backMouse.containsMouse ? Theme.red : Theme.border
                anchors.verticalCenter: parent.verticalCenter
                Behavior on color { ColorAnimation { duration: 150 } }
                Icon {
                    anchors.centerIn: parent
                    name: "back"
                    size: 20
                    color: backMouse.containsMouse ? Theme.redText : Theme.text
                    mirrorInArabic: true
                }
                MouseArea {
                    id: backMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.StackView.view.pop()
                }
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                Text {
                    text: root.title
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: 26
                    font.weight: Font.Bold
                }
                Text {
                    visible: root.subtitle !== ""
                    text: root.subtitle
                    color: Theme.sub
                    font.family: Theme.font
                    font.pixelSize: 14
                }
            }
        }
    }

    Item {
        id: body
        width: root.contentWidth
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: header.bottom
        anchors.topMargin: 20
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
    }
}
