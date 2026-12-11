import QtQuick
import "."

// First login of a student: must change the password (it is still the ID)
Item {
    id: page
    property string error: ""

    function save() {
        var result = backend.setFirstPassword(newField.text, confirmField.text)
        if (result !== "") {
            error = Theme.t(result)
        } else {
            Theme.toast(Theme.t("Password changed"), true)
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
        width: 460
        height: content.implicitHeight + padding * 2
        anchors.centerIn: parent
        padding: 36
        radius: 28

        Column {
            id: content
            width: parent.width
            spacing: 18

            Rectangle {
                width: 64; height: 64; radius: 20
                color: Theme.redSoft
                anchors.horizontalCenter: parent.horizontalCenter
                Icon { anchors.centerIn: parent; name: "lock"; size: 30; color: Theme.redText }
                SequentialAnimation on rotation {
                    loops: 1
                    NumberAnimation { to: -10; duration: 120 }
                    NumberAnimation { to: 10; duration: 160 }
                    NumberAnimation { to: 0; duration: 140 }
                }
            }

            Column {
                width: parent.width
                spacing: 6
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: Theme.t("Choose a new password")
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: 24
                    font.weight: Font.Bold
                }
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: Theme.t("This is your first login. Change the password that is your ID.")
                    color: Theme.sub
                    font.family: Theme.font
                    font.pixelSize: 14
                    wrapMode: Text.WordWrap
                }
            }

            AppField {
                id: newField
                width: parent.width
                label: Theme.t("New password")
                icon: "lock"
                password: true
                onAccepted: confirmField.focusField()
                Component.onCompleted: focusField()
            }

            AppField {
                id: confirmField
                width: parent.width
                label: Theme.t("Confirm new password")
                icon: "lock"
                password: true
                onAccepted: page.save()
            }

            PasswordRules {
                password: newField.text
                confirm: confirmField.text
                checkId: true
            }

            Text {
                visible: page.error !== ""
                width: parent.width
                text: page.error
                color: Theme.redText
                font.family: Theme.font
                font.pixelSize: 13
                font.weight: Font.DemiBold
                wrapMode: Text.WordWrap
            }

            AppButton {
                width: parent.width
                height: 50
                text: Theme.t("Save and continue")
                icon: "check"
                onClicked: page.save()
            }

            AppButton {
                anchors.horizontalCenter: parent.horizontalCenter
                kind: "ghost"
                text: Theme.t("Back to sign in")
                onClicked: backend.logout()
            }
        }
    }
}
