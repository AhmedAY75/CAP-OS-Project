import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "."

// Doctor / TA: start the attendance, show the big code, add / remove students, close it
PageFrame {
    id: page
    title: Theme.t("Attendance")
    subtitle: Theme.t("Start, follow and close the attendance")

    property var session: backend.openSession()
    property var myCourses: backend.myCourses()
    readonly property string type: backend.sessionType

    function reload() {
        session = backend.openSession()
        myCourses = backend.myCourses()
    }

    function start(code) {
        var result = backend.startAttendance(code)
        if (result !== "") Theme.toast(Theme.t(result), false)
        reload()
    }

    function addStudent() {
        var result = backend.addToSession(addField.text)
        if (result !== "") {
            Theme.toast(Theme.t(result), false)
        } else {
            Theme.toast(Theme.t("Student added"), true)
            addField.text = ""
        }
        reload()
    }

    ConfirmDialog {
        id: closeDialog
        title: Theme.t("Close the attendance?")
        message: Theme.t("Students can't enter the code after you close it.")
        confirmText: Theme.t("Close attendance")
        onConfirmed: {
            backend.closeAttendance()
            Theme.toast(Theme.t("Attendance closed"), true)
            page.reload()
        }
    }

    // ===================== No open attendance: choose a course =====================
    Column {
        anchors.fill: parent
        spacing: 18
        visible: !page.session.open

        Text {
            text: Theme.t("Choose a course to start a new") + " " + Theme.t(page.type)
            color: Theme.sub
            font.family: Theme.font
            font.pixelSize: 16
        }

        Text {
            visible: page.myCourses.length === 0
            text: Theme.t("You have no courses.")
            color: Theme.muted
            font.family: Theme.font
            font.pixelSize: 15
        }

        GridLayout {
            width: parent.width
            columns: 2
            rowSpacing: 18
            columnSpacing: 18

            Repeater {
                model: page.myCourses
                delegate: Card {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredHeight: 200
                    padding: 26

                    Column {
                        spacing: 8
                        Rectangle {
                            height: 28
                            width: cc.implicitWidth + 22
                            radius: 9
                            color: Theme.redSoft
                            Text {
                                id: cc
                                anchors.centerIn: parent
                                text: modelData.code
                                color: Theme.redText
                                font.family: Theme.font
                                font.pixelSize: 13
                                font.weight: Font.Bold
                            }
                        }
                        Text {
                            text: modelData.name
                            color: Theme.text
                            font.family: Theme.font
                            font.pixelSize: 21
                            font.weight: Font.Bold
                        }
                    }

                    Row {
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        spacing: 6
                        Text {
                            text: Theme.t("Next") + ":"
                            color: Theme.muted
                            font.family: Theme.font
                            font.pixelSize: 14
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: Theme.t(page.type) + " " + (modelData.given + 1)
                            color: Theme.text
                            font.family: Theme.font
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    AppButton {
                        anchors.bottom: parent.bottom
                        anchors.right: parent.right
                        text: Theme.t("Start")
                        icon: "play"
                        onClicked: page.start(modelData.code)
                    }
                }
            }
        }
    }

    // ===================== Open attendance =====================
    RowLayout {
        anchors.fill: parent
        spacing: 22
        visible: page.session.open === true

        // ----- The big code -----
        Card {
            id: codeCard
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredWidth: 3
            radius: 28
            padding: 34

            Row {
                spacing: 10
                Rectangle {
                    width: 12; height: 12; radius: 6
                    color: Theme.green
                    anchors.verticalCenter: parent.verticalCenter
                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        NumberAnimation { to: 0.25; duration: 700 }
                        NumberAnimation { to: 1; duration: 700 }
                    }
                }
                Text {
                    text: (page.session.courseName || "") + "  ·  " + Theme.t(page.session.type || "") + " " + (page.session.number || "")
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: 18
                    font.weight: Font.Bold
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Column {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -24
                spacing: 16

                // The QR code of the attendance code (students scan it with the phone camera)
                QrView {
                    anchors.horizontalCenter: parent.horizontalCenter
                    // As big as possible (250), smaller on short screens so nothing overlaps
                    width: Math.max(140, Math.min(250, codeCard.height - 330))
                    height: width
                    text: page.session.open ? String(page.session.code) : ""
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Theme.t("Attendance code")
                    color: Theme.sub
                    font.family: Theme.font
                    font.pixelSize: 18
                    font.weight: Font.DemiBold
                }

                // Each digit in its own box. They pop in one after another
                Row {
                    id: digits
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 16
                    LayoutMirroring.enabled: false
                    Repeater {
                        model: String(page.session.code || "").split("")
                        delegate: Rectangle {
                            id: box
                            required property string modelData
                            required property int index
                            width: 78; height: 98; radius: 20
                            color: Theme.red
                            scale: 0
                            Component.onCompleted: pop.start()
                            SequentialAnimation {
                                id: pop
                                PauseAnimation { duration: box.index * 120 }
                                NumberAnimation { target: box; property: "scale"; to: 1; duration: 450; easing.type: Easing.OutBack }
                            }
                            Text {
                                anchors.centerIn: parent
                                text: box.modelData
                                color: "#FFFFFF"
                                font.family: Theme.font
                                font.pixelSize: 58
                                font.weight: Font.Bold
                            }
                        }
                    }
                }
            }

            AppButton {
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                kind: "danger"
                icon: "stop"
                text: Theme.t("Close attendance")
                onClicked: closeDialog.open()
            }
        }

        // ----- Present students -----
        Card {
            Layout.fillHeight: true
            Layout.preferredWidth: 420
            Layout.maximumWidth: 440
            radius: 28
            padding: 24

            Column {
                id: side
                width: parent.width
                spacing: 16

                Row {
                    spacing: 10
                    CountText {
                        value: page.session.students ? page.session.students.length : 0
                        font.pixelSize: 40
                        font.weight: Font.Bold
                        color: Theme.text
                    }
                    Text {
                        text: Theme.t("Present")
                        color: Theme.sub
                        font.family: Theme.font
                        font.pixelSize: 16
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 9
                    }
                }

                Row {
                    width: parent.width
                    spacing: 8
                    AppField {
                        id: addField
                        width: parent.width - addButton.width - 8
                        placeholder: Theme.t("Student ID")
                        icon: "user"
                        onAccepted: page.addStudent()
                    }
                    AppButton {
                        id: addButton
                        width: 48
                        height: 48
                        icon: "plus"
                        onClicked: page.addStudent()
                    }
                }
            }

            Text {
                visible: page.session.students && page.session.students.length === 0
                anchors.centerIn: list
                text: Theme.t("No one is present yet.")
                color: Theme.muted
                font.family: Theme.font
                font.pixelSize: 14
            }

            ListView {
                id: list
                anchors.top: side.bottom
                anchors.topMargin: 14
                anchors.bottom: parent.bottom
                width: parent.width
                clip: true
                spacing: 8
                model: page.session.students || []
                boundsBehavior: Flickable.StopAtBounds

                delegate: Rectangle {
                    id: row
                    required property var modelData
                    width: ListView.view.width
                    height: 56
                    radius: 14
                    color: rowMouse.containsMouse ? Theme.surface2 : "transparent"
                    border.width: 1
                    border.color: Theme.border

                    MouseArea { id: rowMouse; anchors.fill: parent; hoverEnabled: true }

                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        spacing: 12
                        Rectangle {
                            width: 34; height: 34; radius: 17
                            color: Theme.greenSoft
                            anchors.verticalCenter: parent.verticalCenter
                            Icon { anchors.centerIn: parent; name: "check"; size: 16; stroke: 2.4; color: Theme.green }
                        }
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            width: row.width - 12 - 34 - 12 - bonusBox.width - trashButton.width - 24
                            Text {
                                width: parent.width
                                text: row.modelData.name
                                color: Theme.text
                                font.family: Theme.font
                                font.pixelSize: 14
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                            }
                            Text {
                                text: row.modelData.id
                                color: Theme.sub
                                font.family: Theme.font
                                font.pixelSize: 12
                            }
                        }
                    }

                    // Bonus:  -  [star 2]  +
                    Row {
                        id: bonusBox
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: trashButton.left
                        anchors.rightMargin: 4
                        spacing: 2
                        LayoutMirroring.enabled: false

                        function change(step) {
                            var result = backend.setBonus(row.modelData.id, row.modelData.bonus + step)
                            if (result !== "") Theme.toast(Theme.t(result), false)
                            page.reload()
                        }

                        IconButton {
                            size: 28
                            icon: "minus"
                            tip: Theme.t("Remove bonus")
                            iconColor: Theme.muted
                            hoverColor: Theme.gold
                            anchors.verticalCenter: parent.verticalCenter
                            onClicked: bonusBox.change(-1)
                        }
                        Rectangle {
                            width: 50; height: 30; radius: 15
                            color: row.modelData.bonus > 0 ? Theme.goldSoft : Theme.surface2
                            border.width: 1
                            border.color: row.modelData.bonus > 0 ? Theme.gold : Theme.border
                            anchors.verticalCenter: parent.verticalCenter
                            Row {
                                anchors.centerIn: parent
                                spacing: 4
                                Icon {
                                    name: "star"
                                    size: 14
                                    stroke: 2
                                    color: row.modelData.bonus > 0 ? Theme.gold : Theme.muted
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                                Text {
                                    text: row.modelData.bonus
                                    color: row.modelData.bonus > 0 ? Theme.gold : Theme.muted
                                    font.family: Theme.font
                                    font.pixelSize: 13
                                    font.weight: Font.Bold
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }
                            ToolTip.visible: bonusMouse.containsMouse
                            ToolTip.text: Theme.t("Bonus")
                            MouseArea { id: bonusMouse; anchors.fill: parent; hoverEnabled: true }
                        }
                        IconButton {
                            size: 28
                            icon: "plus"
                            tip: Theme.t("Give bonus")
                            iconColor: Theme.gold
                            hoverColor: Theme.gold
                            anchors.verticalCenter: parent.verticalCenter
                            onClicked: bonusBox.change(1)
                        }
                    }

                    IconButton {
                        id: trashButton
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        size: 34
                        icon: "trash"
                        iconColor: Theme.muted
                        onClicked: {
                            backend.removeFromSession(row.modelData.id)
                            Theme.toast(Theme.t("Student removed"), true)
                            page.reload()
                        }
                    }
                }

                add: Transition {
                    NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 300 }
                    NumberAnimation { property: "scale"; from: 0.9; to: 1; duration: 300; easing.type: Easing.OutBack }
                }
            }
        }
    }
}
