import QtQuick
import QtQuick.Effects
import "."

// A white (or dark) box with rounded corners and a soft shadow
Item {
    id: root
    default property alias content: inner.data
    property real radius: 20
    property real padding: 24
    property color color: Theme.surface
    property color borderColor: Theme.border
    property real shadowSize: 1.0

    MultiEffect {
        source: bg
        anchors.fill: bg
        shadowEnabled: true
        shadowColor: Theme.shadow
        shadowOpacity: Theme.shadowOpacity * root.shadowSize
        shadowBlur: 1.0
        shadowVerticalOffset: 6
        blurMax: 32
    }

    Rectangle {
        id: bg
        anchors.fill: parent
        radius: root.radius
        color: root.color
        border.width: 1
        border.color: root.borderColor
        Behavior on color { ColorAnimation { duration: 250 } }
    }

    Item {
        id: inner
        anchors.fill: parent
        anchors.margins: root.padding
    }
}
