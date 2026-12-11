import QtQuick
import "."

// Draws a QR code for a text. The squares come from backend.qrCode().
// Every square is a Rectangle, so the QR is sharp on any screen (even 4K).
Rectangle {
    id: root
    property string text: ""
    property var qr: text !== "" ? backend.qrCode(text) : ({ size: 0, cells: [] })
    readonly property real cell: qr.size > 0 ? Math.floor((width - 32) / qr.size) : 0

    width: 180
    height: 180
    radius: 16
    color: "#FFFFFF"          // a QR code always needs a white background
    border.width: 1
    border.color: Theme.border

    // Appears with a small zoom
    scale: 0.6
    opacity: 0
    Component.onCompleted: { scale = 1; opacity = 1 }
    Behavior on scale { NumberAnimation { duration: 500; easing.type: Easing.OutBack } }
    Behavior on opacity { NumberAnimation { duration: 400 } }

    Grid {
        anchors.centerIn: parent
        columns: root.qr.size
        LayoutMirroring.enabled: false
        Repeater {
            model: root.qr.cells
            delegate: Rectangle {
                required property bool modelData
                width: root.cell
                height: root.cell
                color: modelData ? "#111111" : "#FFFFFF"
                antialiasing: false
            }
        }
    }
}
