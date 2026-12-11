import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "."

// Admin: show, add and delete courses
PageFrame {
    id: page
    title: Theme.t("Courses")
    subtitle: Theme.t("Add and delete courses and times")

    property var list: backend.allCourses()
    property bool adding: false
    property string toDelete: ""
    property string error: ""

    function reload() { list = backend.allCourses() }

    function save() {
        var result = backend.addCourse(codeField.text, nameField.text, levelBox.currentValue,
                                       doctorBox.currentValue, taBox.currentValue,
                                       lectureField.text, sectionField.text)
        if (result !== "") {
            error = Theme.t(result)
            return
        }
        error = ""
        Theme.toast(Theme.t("Course added"), true)
        codeField.text = ""; nameField.text = ""; lectureField.text = ""; sectionField.text = ""
        adding = false
        reload()
    }

    ConfirmDialog {
        id: deleteDialog
        title: Theme.t("Delete this course?")
        message: page.toDelete + " — " + Theme.t("Its lectures and sections stay saved.")
        confirmText: Theme.t("Delete")
        onConfirmed: {
            backend.deleteCourse(page.toDelete)
            Theme.toast(Theme.t("Course deleted"), true)
            page.reload()
        }
    }

    AppButton {
        id: addButton
        anchors.right: parent.right
        y: -64
        text: page.adding ? Theme.t("Cancel") : Theme.t("Add course")
        icon: page.adding ? "x" : "plus"
        kind: page.adding ? "secondary" : "primary"
        onClicked: { page.adding = !page.adding; page.error = "" }
    }

    Flickable {
        anchors.fill: parent
        contentHeight: column.height + 20
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar {}

        Column {
            id: column
            width: parent.width
            spacing: 18

            // ----- The form for a new course (opens with an animation) -----
            Item {
                width: parent.width
                height: page.adding ? form.height : 0
                clip: true
                Behavior on height { NumberAnimation { duration: 350; easing.type: Easing.OutCubic } }

                Card {
                    id: form
                    width: parent.width
                    height: formColumn.implicitHeight + padding * 2
                    padding: 26
                    radius: 22
                    opacity: page.adding ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 250 } }

                    Column {
                        id: formColumn
                        width: parent.width
                        spacing: 16

                        Text {
                            text: Theme.t("New course")
                            color: Theme.text
                            font.family: Theme.font
                            font.pixelSize: 19
                            font.weight: Font.Bold
                        }

                        GridLayout {
                            width: parent.width
                            columns: 3
                            rowSpacing: 14
                            columnSpacing: 16

                            AppField { id: codeField; Layout.fillWidth: true; label: Theme.t("Course code"); placeholder: "SE301" }
                            AppField { id: nameField; Layout.fillWidth: true; Layout.columnSpan: 2; label: Theme.t("Course name"); placeholder: "Operating Systems" }
                            AppCombo {
                                id: levelBox
                                Layout.fillWidth: true
                                label: Theme.t("Level")
                                model: [1, 2, 3, 4].map(function(n) { return { text: Theme.t("Level") + " " + n, value: n } })
                            }
                            AppCombo {
                                id: doctorBox
                                Layout.fillWidth: true
                                label: Theme.t("Doctor")
                                model: backend.staffList("Doctor").map(function(u) { return { text: u.name + " (" + u.id + ")", value: u.id } })
                            }
                            AppCombo {
                                id: taBox
                                Layout.fillWidth: true
                                label: Theme.t("TA")
                                model: backend.staffList("TA").map(function(u) { return { text: u.name + " (" + u.id + ")", value: u.id } })
                            }
                            AppField { id: lectureField; Layout.fillWidth: true; label: Theme.t("Lecture day and time"); icon: "clock"; placeholder: "Sunday 10:00" }
                            AppField { id: sectionField; Layout.fillWidth: true; label: Theme.t("Section day and time"); icon: "clock"; placeholder: "Monday 12:00" }
                            AppButton {
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignBottom
                                height: 48
                                text: Theme.t("Save")
                                icon: "check"
                                onClicked: page.save()
                            }
                        }

                        Text {
                            visible: page.error !== ""
                            text: page.error
                            color: Theme.redText
                            font.family: Theme.font
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                        }
                    }
                }
            }

            Text {
                visible: page.list.length === 0
                text: Theme.t("No courses yet.")
                color: Theme.muted
                font.family: Theme.font
                font.pixelSize: 15
            }

            // ----- The courses -----
            Repeater {
                model: page.list
                delegate: Card {
                    required property var modelData
                    id: courseCard
                    width: column.width
                    height: courseInfo.implicitHeight + padding * 2
                    padding: 24
                    radius: 22

                    Column {
                        id: courseInfo
                        width: parent.width - 130
                        spacing: 8
                        Row {
                            spacing: 8
                            Rectangle {
                                height: 28; width: a1.implicitWidth + 22; radius: 9; color: Theme.redSoft
                                Text { id: a1; anchors.centerIn: parent; text: modelData.code; color: Theme.redText; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.Bold }
                            }
                            Rectangle {
                                height: 28; width: a2.implicitWidth + 22; radius: 9; color: Theme.surface2
                                Text { id: a2; anchors.centerIn: parent; text: Theme.t("Level") + " " + modelData.level; color: Theme.sub; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.DemiBold }
                            }
                        }
                        Text { text: modelData.name; color: Theme.text; font.family: Theme.font; font.pixelSize: 20; font.weight: Font.Bold }
                        Row {
                            spacing: 8
                            Icon { name: "user"; size: 16; color: Theme.sub; anchors.verticalCenter: parent.verticalCenter }
                            Text { text: modelData.doctor; color: Theme.text; font.family: Theme.font; font.pixelSize: 14; font.weight: Font.DemiBold }
                        }
                        TimeChips { width: parent.width; times: modelData.lectureTime }
                        Row {
                            width: parent.width
                            spacing: 8
                            Icon { name: "users"; size: 16; color: Theme.sub; anchors.verticalCenter: parent.verticalCenter }
                            Text { width: parent.width - 30; text: modelData.ta; color: Theme.text; font.family: Theme.font; font.pixelSize: 14; font.weight: Font.DemiBold; wrapMode: Text.WordWrap }
                        }
                        TimeChips { width: parent.width; times: modelData.sectionTime }
                    }

                    AppButton {
                        anchors.right: parent.right
                        anchors.top: parent.top
                        kind: "secondary"
                        icon: "trash"
                        text: Theme.t("Delete")
                        onClicked: { page.toDelete = modelData.code; deleteDialog.open() }
                    }
                }
            }
        }
    }
}
