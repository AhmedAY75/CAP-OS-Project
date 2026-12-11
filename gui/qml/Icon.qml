import QtQuick
import QtQuick.Shapes
import "."

// Draws one icon from Theme.icons in any color and size
Item {
    id: root
    property string name: ""
    property color color: Theme.text
    property real size: 20
    property real stroke: 1.9
    property bool mirrorInArabic: false

    width: size
    height: size

    transform: Scale {
        origin.x: root.width / 2
        xScale: (root.mirrorInArabic && Theme.arabic) ? -1 : 1
    }

    Shape {
        width: 24
        height: 24
        scale: root.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.color
            strokeWidth: root.stroke
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: Theme.icons[root.name] || "" }
        }
    }
}
