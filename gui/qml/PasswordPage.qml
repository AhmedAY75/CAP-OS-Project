import QtQuick
import "."

// Change password (every user)
PageFrame {
    id: page
    title: Theme.t("Change password")
    subtitle: Theme.t("Keep your account safe")

    property string error: ""

    function save() {
        var result = backend.changePassword(oldField.text, newField.text, confirmField.text)
        if (result !== "") {
            error = Theme.t(result)
        } else {
            Theme.toast(Theme.t("Password changed"), true)
            page.StackView.view.pop()
        }
    }

    Card {
        width: 480
        height: content.implicitHeight + padding * 2
        anchors.horizontalCenter: parent.horizontalCenter
        padding: 34
        radius: 26

        Column {
            id: content
            width: parent.width
            spacing: 18

            AppField {
                id: oldField
                width: parent.width
                label: Theme.t("Old password")
                icon: "lock"
                password: true
                Component.onCompleted: focusField()
                onAccepted: newField.focusField()
            }
            AppField {
                id: newField
                width: parent.width
                label: Theme.t("New password")
                icon: "lock"
                password: true
                onAccepted: confirmField.focusField()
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
                checkId: backend.role === "Student"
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
                text: Theme.t("Save")
                icon: "check"
                onClicked: page.save()
            }
        }
    }
}
