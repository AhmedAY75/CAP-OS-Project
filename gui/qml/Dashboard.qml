import QtQuick
import QtQuick.Controls.Basic
import "."

// The dashboard of every user: top bar + pages (home tiles, then inner pages)
Item {
    id: root

    TopBar {
        id: bar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        z: 2
        // Open the OS Demo page (only if it is not already open)
        onOsDemoClicked: {
            if (pages.currentItem.objectName !== "osDemo")
                pages.push(Qt.createComponent(Qt.resolvedUrl("OsDemoPage.qml")))
        }
    }

    StackView {
        id: pages
        anchors.top: bar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        clip: true
        initialItem: Component { HomeView {} }

        readonly property real dir: Theme.arabic ? -1 : 1

        pushEnter: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 320; easing.type: Easing.OutCubic }
                NumberAnimation { property: "x"; from: 70 * pages.dir; to: 0; duration: 380; easing.type: Easing.OutCubic }
            }
        }
        pushExit: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 220 }
                NumberAnimation { property: "x"; from: 0; to: -40 * pages.dir; duration: 260 }
            }
        }
        popEnter: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 320; easing.type: Easing.OutCubic }
                NumberAnimation { property: "x"; from: -40 * pages.dir; to: 0; duration: 380; easing.type: Easing.OutCubic }
            }
        }
        popExit: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 220 }
                NumberAnimation { property: "x"; from: 0; to: 70 * pages.dir; duration: 260 }
            }
        }
    }
}
