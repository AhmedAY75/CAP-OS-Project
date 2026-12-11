import QtQuick
import "."

// Soft circles that move slowly behind the login screens (animation)
Item {
    id: root
    anchors.fill: parent
    clip: true

    Repeater {
        model: [
            { size: 520, x: -0.12, y: -0.18, color: "red",  time: 16000, dx: 60,  dy: 40 },
            { size: 420, x: 0.78,  y: 0.55,  color: "gray", time: 19000, dx: -50, dy: -60 },
            { size: 260, x: 0.70,  y: -0.08, color: "red",  time: 13000, dx: -40, dy: 50 }
        ]
        delegate: Rectangle {
            required property var modelData
            width: modelData.size
            height: modelData.size
            radius: width / 2
            color: modelData.color === "red" ? Theme.red : Theme.gray
            opacity: Theme.dark ? 0.16 : 0.08
            property real baseX: root.width * modelData.x
            property real baseY: root.height * modelData.y
            property real moveX: 0
            property real moveY: 0
            x: baseX + moveX
            y: baseY + moveY

            SequentialAnimation on moveX {
                loops: Animation.Infinite
                NumberAnimation { to: modelData.dx; duration: modelData.time; easing.type: Easing.InOutSine }
                NumberAnimation { to: 0; duration: modelData.time; easing.type: Easing.InOutSine }
            }
            SequentialAnimation on moveY {
                loops: Animation.Infinite
                NumberAnimation { to: modelData.dy; duration: modelData.time * 1.3; easing.type: Easing.InOutSine }
                NumberAnimation { to: 0; duration: modelData.time * 1.3; easing.type: Easing.InOutSine }
            }
        }
    }
}
