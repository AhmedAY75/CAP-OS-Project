import QtQuick
import QtQuick.Controls.Basic
import "."

// The main window. It shows the login screen, the first-password screen,
// or the dashboard, depending on backend.screen
ApplicationWindow {
    id: app
    width: 1280
    height: 820
    minimumWidth: 1040
    minimumHeight: 700
    visible: true
    title: "CAP - Class Attendance & Participation"
    color: Theme.bg
    font.family: Theme.font

    Behavior on color { ColorAnimation { duration: 250 } }

    Component { id: loginPage; LoginPage {} }
    Component { id: firstPasswordPage; FirstPasswordPage {} }
    Component { id: dashboardPage; Dashboard {} }

    function pageFor(screen) {
        if (screen === "login") return loginPage
        if (screen === "firstPassword") return firstPasswordPage
        return dashboardPage
    }

    Item {
        anchors.fill: parent

        // Arabic: the whole layout goes from right to left
        LayoutMirroring.enabled: Theme.arabic
        LayoutMirroring.childrenInherit: true

        StackView {
            id: screens
            anchors.fill: parent
            initialItem: loginPage

            replaceEnter: Transition {
                ParallelAnimation {
                    NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 450; easing.type: Easing.OutCubic }
                    NumberAnimation { property: "scale"; from: 0.96; to: 1; duration: 450; easing.type: Easing.OutCubic }
                }
            }
            replaceExit: Transition {
                ParallelAnimation {
                    NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 250 }
                    NumberAnimation { property: "scale"; from: 1; to: 1.03; duration: 250 }
                }
            }
        }

        Toast { id: toast }
    }

    Connections {
        target: backend
        function onScreenChanged() {
            screens.replace(null, app.pageFor(backend.screen))
        }
    }

    Connections {
        target: Theme
        function onToast(message, ok) { toast.show(message, ok) }
    }
}
