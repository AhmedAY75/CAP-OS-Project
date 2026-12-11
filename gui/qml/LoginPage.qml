import QtQuick
import QtQuick.Controls.Basic
import "."

// Login screen
Item {
    id: page
    property string error: ""

    function signIn() {
        error = ""
        var result = backend.login(idField.text, passwordField.text)
        if (result !== "") {
            error = Theme.t(result)
            shake.start()
        }
    }

    Background {}

    SettingsButtons {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 24
    }

    Card {
        id: card
        width: 440
        height: content.implicitHeight + padding * 2
        anchors.centerIn: parent
        padding: 36
        radius: 28

        transform: Translate { id: shakeMove }

        // Entrance animation
        opacity: 0
        Component.onCompleted: { appear.start(); idField.focusField() }
        ParallelAnimation {
            id: appear
            NumberAnimation { target: card; property: "opacity"; to: 1; duration: 600; easing.type: Easing.OutCubic }
            NumberAnimation { target: card; property: "anchors.verticalCenterOffset"; from: 40; to: 0; duration: 700; easing.type: Easing.OutCubic }
        }

        // Shakes the card when the password is wrong
        SequentialAnimation {
            id: shake
            loops: 1
            NumberAnimation { target: shakeMove; property: "x"; to: -12; duration: 50 }
            NumberAnimation { target: shakeMove; property: "x"; to: 12; duration: 80 }
            NumberAnimation { target: shakeMove; property: "x"; to: -8; duration: 70 }
            NumberAnimation { target: shakeMove; property: "x"; to: 6; duration: 60 }
            NumberAnimation { target: shakeMove; property: "x"; to: 0; duration: 50 }
        }

        Column {
            id: content
            width: parent.width
            spacing: 18

            Logo {
                anchors.horizontalCenter: parent.horizontalCenter
                // The word "cap" is on the left side of the picture.
                // This moves the logo a little to the right, so "cap" is in the middle.
                // (In Arabic the layout is mirrored, so the number is turned around.)
                anchors.horizontalCenterOffset: Theme.arabic ? -19 : 19
                logoHeight: 120
            }

            Column {
                width: parent.width
                spacing: 4
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: Theme.t("Welcome back")
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: 26
                    font.weight: Font.Bold
                }
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: Theme.t("Sign in with your university ID")
                    color: Theme.sub
                    font.family: Theme.font
                    font.pixelSize: 14
                }
            }

            AppField {
                id: idField
                width: parent.width
                label: Theme.t("University ID or username")
                icon: "id"
                onAccepted: passwordField.focusField()
            }

            AppField {
                id: passwordField
                width: parent.width
                label: Theme.t("Password")
                icon: "lock"
                password: true
                onAccepted: page.signIn()
            }

            // Error message
            Rectangle {
                width: parent.width
                height: page.error !== "" ? errorText.implicitHeight + 20 : 0
                radius: 10
                color: Theme.redSoft
                clip: true
                opacity: page.error !== "" ? 1 : 0
                Behavior on height { NumberAnimation { duration: 200 } }
                Behavior on opacity { NumberAnimation { duration: 200 } }
                Text {
                    id: errorText
                    anchors.centerIn: parent
                    width: parent.width - 24
                    horizontalAlignment: Text.AlignHCenter
                    text: page.error
                    color: Theme.redText
                    font.family: Theme.font
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    wrapMode: Text.WordWrap
                }
            }

            AppButton {
                width: parent.width
                height: 50
                text: Theme.t("Sign in")
                icon: "arrow"
                fontSize: 15
                onClicked: page.signIn()
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: Theme.t("Students: your first password is your ID.")
                color: Theme.muted
                font.family: Theme.font
                font.pixelSize: 12
            }
        }
    }
}
