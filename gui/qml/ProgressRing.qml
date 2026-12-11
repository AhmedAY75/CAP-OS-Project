import QtQuick
import QtQuick.Shapes
import "."

// A circle that fills up to show attended / total (animation)
Item {
    id: root
    property int attended: 0
    property int total: 0
    property color color: Theme.red
    property real size: 96
    property real progress: 0
    readonly property real target: total === 0 ? 0 : attended / total

    width: size
    height: size

    onTargetChanged: progress = target
    Component.onCompleted: progress = target
    Behavior on progress { NumberAnimation { duration: 1100; easing.type: Easing.OutCubic } }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: Theme.surface2
            strokeWidth: 9
            fillColor: "transparent"
            PathAngleArc {
                centerX: root.size / 2; centerY: root.size / 2
                radiusX: root.size / 2 - 6; radiusY: root.size / 2 - 6
                startAngle: 0; sweepAngle: 360
            }
        }
        ShapePath {
            strokeColor: root.progress > 0.001 ? root.color : "transparent"
            strokeWidth: 9
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.size / 2; centerY: root.size / 2
                radiusX: root.size / 2 - 6; radiusY: root.size / 2 - 6
                startAngle: -90
                sweepAngle: Math.max(0.01, 360 * root.progress)
            }
        }
    }

    Column {
        anchors.centerIn: parent
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.attended + "/" + root.total
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: root.size * 0.22
            font.weight: Font.Bold
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Math.round(root.progress * 100) + "%"
            color: Theme.sub
            font.family: Theme.font
            font.pixelSize: root.size * 0.13
        }
    }
}
