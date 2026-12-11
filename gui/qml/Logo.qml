import QtQuick
import QtQuick.Window
import "."

// The CAP logo in its real colors (the same in light and dark mode).
// It is a vector picture (SVG), so it is sharp on any screen, even 4K.
Item {
    id: root
    property real logoHeight: 48
    property bool showTagline: true

    width: logo.width
    height: logo.height

    Image {
        id: logo
        source: root.showTagline ? "qrc:/logo.svg" : "qrc:/logo_mark.svg"
        height: root.logoHeight
        width: height * (root.showTagline ? 1303 / 790 : 1303 / 660)
        // Draw the SVG at the real number of screen pixels (x2 for extra sharpness)
        sourceSize.width: width * Screen.devicePixelRatio * 2
        sourceSize.height: height * Screen.devicePixelRatio * 2
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
    }
}
