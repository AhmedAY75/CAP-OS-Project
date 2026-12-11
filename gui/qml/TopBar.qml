import QtQuick
import "."

// The bar at the top of every dashboard: logo, user, language, dark mode, logout
Rectangle {
    id: root
    height: 76
    signal osDemoClicked()
    color: Theme.surface
    Behavior on color { ColorAnimation { duration: 250 } }

    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: Theme.border
    }

    Logo {
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: 28
        logoHeight: 46
        showTagline: false
    }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: 24
        spacing: 14

        // OS project: opens the OS Demo page (doctors and TAs only)
        AppButton {
            visible: backend.role === "Doctor" || backend.role === "TA"
            kind: "secondary"
            icon: "layers"
            text: Theme.t("OS Demo")
            anchors.verticalCenter: parent.verticalCenter
            onClicked: root.osDemoClicked()
        }

        SettingsButtons { anchors.verticalCenter: parent.verticalCenter }

        Rectangle { width: 1; height: 32; color: Theme.border; anchors.verticalCenter: parent.verticalCenter }

        // The user: first letters of the name in a red circle, name and role
        Row {
            spacing: 10
            anchors.verticalCenter: parent.verticalCenter

            Rectangle {
                width: 40; height: 40; radius: 20
                color: Theme.red
                anchors.verticalCenter: parent.verticalCenter
                Text {
                    anchors.centerIn: parent
                    text: {
                        var parts = backend.userName.replace("Dr. ", "").replace("Eng. ", "").split(" ")
                        var letters = parts[0] ? parts[0][0] : ""
                        if (parts.length > 1 && parts[1]) letters += parts[1][0]
                        return letters.toUpperCase()
                    }
                    color: "#FFFFFF"
                    font.family: Theme.font
                    font.pixelSize: 15
                    font.weight: Font.Bold
                }
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                Text {
                    text: backend.userName
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                }
                Text {
                    text: Theme.t(backend.role)
                    color: Theme.sub
                    font.family: Theme.font
                    font.pixelSize: 12
                }
            }
        }

        AppButton {
            kind: "secondary"
            icon: "logout"
            text: Theme.t("Logout")
            anchors.verticalCenter: parent.verticalCenter
            onClicked: backend.logout()
        }
    }
}
