import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Shapes
import "."

// Student: type the 4-digit attendance code
PageFrame {
    id: page
    title: Theme.t("Enter attendance code")
    subtitle: Theme.t("Type the code on the screen")

    property string error: ""
    property var result: null

    function submit() {
        if (codeInput.text.length < 4) return
        var answer = backend.enterCode(codeInput.text)
        if (answer.ok) {
            result = answer
            error = ""
            drawCheck.restart()
        } else {
            error = Theme.t(answer.message)
            shake.start()
            codeInput.text = ""
        }
    }

    Card {
        id: card
        width: 560
        height: 470
        anchors.horizontalCenter: parent.horizontalCenter
        padding: 40
        radius: 28
        transform: Translate { id: shakeMove }

        SequentialAnimation {
            id: shake
            NumberAnimation { target: shakeMove; property: "x"; to: -12; duration: 50 }
            NumberAnimation { target: shakeMove; property: "x"; to: 12; duration: 80 }
            NumberAnimation { target: shakeMove; property: "x"; to: -8; duration: 70 }
            NumberAnimation { target: shakeMove; property: "x"; to: 0; duration: 60 }
        }

        // ----- Typing the code -----
        Column {
            anchors.fill: parent
            spacing: 22
            visible: page.result === null

            Rectangle {
                width: 70; height: 70; radius: 22
                color: Theme.redSoft
                anchors.horizontalCenter: parent.horizontalCenter
                Icon { anchors.centerIn: parent; name: "qr"; size: 34; color: Theme.redText }
            }

            Column {
                width: parent.width
                spacing: 6
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: Theme.t("Enter the attendance code")
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: 24
                    font.weight: Font.Bold
                }
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: Theme.t("Look at the doctor's screen and type the 4 numbers.")
                    color: Theme.sub
                    font.family: Theme.font
                    font.pixelSize: 14
                }
            }

            // Four boxes. A hidden text box gets the keys, the boxes show the digits
            Item {
                width: boxes.width
                height: 92
                anchors.horizontalCenter: parent.horizontalCenter

                Row {
                    id: boxes
                    spacing: 14
                    LayoutMirroring.enabled: false      // numbers always go left to right
                    Repeater {
                        model: 4
                        delegate: Rectangle {
                            required property int index
                            readonly property string digit: codeInput.text.length > index ? codeInput.text[index] : ""
                            readonly property bool active: codeInput.activeFocus && codeInput.text.length === index
                            width: 80; height: 92; radius: 18
                            color: digit !== "" ? Theme.redSoft : Theme.surface2
                            border.width: active ? 2 : 1
                            border.color: active ? Theme.red : (digit !== "" ? Theme.red : Theme.border)
                            Behavior on color { ColorAnimation { duration: 150 } }

                            Text {
                                id: digitText
                                anchors.centerIn: parent
                                text: parent.digit
                                color: Theme.text
                                font.family: Theme.font
                                font.pixelSize: 42
                                font.weight: Font.Bold
                                scale: parent.digit !== "" ? 1 : 0.3
                                Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.OutBack } }
                            }
                            // Blinking line in the active box
                            Rectangle {
                                visible: parent.active
                                width: 2; height: 40
                                color: Theme.red
                                anchors.centerIn: parent
                                SequentialAnimation on opacity {
                                    loops: Animation.Infinite
                                    NumberAnimation { to: 0; duration: 500 }
                                    NumberAnimation { to: 1; duration: 500 }
                                }
                            }
                        }
                    }
                }

                TextInput {
                    id: codeInput
                    anchors.fill: parent
                    opacity: 0
                    maximumLength: 4
                    validator: RegularExpressionValidator { regularExpression: /[0-9]{0,4}/ }
                    inputMethodHints: Qt.ImhDigitsOnly
                    cursorVisible: false
                    Component.onCompleted: forceActiveFocus()
                    onTextChanged: { page.error = ""; if (text.length === 4) page.submit() }
                    onAccepted: page.submit()
                }
            }

            Text {
                width: parent.width
                height: 20
                horizontalAlignment: Text.AlignHCenter
                text: page.error
                color: Theme.redText
                font.family: Theme.font
                font.pixelSize: 14
                font.weight: Font.DemiBold
            }

            AppButton {
                width: parent.width
                height: 50
                text: Theme.t("Confirm attendance")
                icon: "check"
                enabled: codeInput.text.length === 4
                onClicked: page.submit()
            }
        }

        // ----- Success -----
        Column {
            anchors.centerIn: parent
            width: parent.width
            spacing: 18
            visible: page.result !== null

            Item {
                width: 130; height: 130
                anchors.horizontalCenter: parent.horizontalCenter

                // Rings that grow and fade
                Repeater {
                    model: 2
                    delegate: Rectangle {
                        required property int index
                        anchors.centerIn: parent
                        width: 110; height: 110; radius: 55
                        color: "transparent"
                        border.width: 3
                        border.color: Theme.green
                        opacity: 0
                        SequentialAnimation on scale {
                            running: page.result !== null
                            loops: Animation.Infinite
                            PauseAnimation { duration: index * 600 }
                            NumberAnimation { from: 0.8; to: 1.5; duration: 1200; easing.type: Easing.OutCubic }
                        }
                        SequentialAnimation on opacity {
                            running: page.result !== null
                            loops: Animation.Infinite
                            PauseAnimation { duration: index * 600 }
                            NumberAnimation { from: 0.6; to: 0; duration: 1200 }
                        }
                    }
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: 110; height: 110; radius: 55
                    color: Theme.green
                    scale: page.result !== null ? 1 : 0
                    Behavior on scale { NumberAnimation { duration: 500; easing.type: Easing.OutBack } }

                    // The check mark draws itself: first the short line, then the long line
                    Shape {
                        id: checkMark
                        width: 58; height: 58
                        anchors.centerIn: parent
                        preferredRendererType: Shape.CurveRenderer
                        property real progress: 0       // 0 = nothing, 1 = full check mark
                        readonly property real first: Math.min(1, progress * 2)
                        readonly property real second: Math.max(0, progress * 2 - 1)

                        ShapePath {
                            strokeColor: "#FFFFFF"
                            strokeWidth: 6
                            fillColor: "transparent"
                            capStyle: ShapePath.RoundCap
                            joinStyle: ShapePath.RoundJoin
                            startX: 13; startY: 30
                            PathLine { x: 13 + 11 * checkMark.first; y: 30 + 11 * checkMark.first }
                            PathLine { x: 24 + 21 * checkMark.second; y: 41 - 23 * checkMark.second }
                        }
                    }
                }

                // Start drawing the check mark after the circle appears
                SequentialAnimation {
                    id: drawCheck
                    PropertyAction { target: checkMark; property: "progress"; value: 0 }
                    PauseAnimation { duration: 250 }
                    NumberAnimation { target: checkMark; property: "progress"; to: 1; duration: 450; easing.type: Easing.OutCubic }
                }
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: Theme.t("You're present")
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 28
                font.weight: Font.Bold
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: page.result ? page.result.course + "  ·  " + Theme.t(page.result.type) + " " + page.result.number : ""
                color: Theme.sub
                font.family: Theme.font
                font.pixelSize: 16
            }
            AppButton {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 200
                text: Theme.t("Done")
                onClicked: page.StackView.view.pop()
            }
        }
    }
}
