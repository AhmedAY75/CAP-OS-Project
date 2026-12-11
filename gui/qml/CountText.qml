import QtQuick
import "."

// A number that counts up to its value (animation)
Text {
    id: root
    property real value: 0
    property string suffix: ""
    property real shown: 0

    text: Math.round(shown) + suffix
    color: Theme.text
    font.family: Theme.font

    onValueChanged: shown = value
    Component.onCompleted: shown = value
    Behavior on shown { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }
}
