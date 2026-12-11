import QtQuick
import QtQuick.Controls.Basic
import "."

// Doctor / TA: the students of one lecture (or section). Add or remove a student,
// give a bonus (0 to 5), and mark a student as absent with an excuse
PageFrame {
    id: page
    title: Theme.t("Attendance grades")
    subtitle: Theme.t("Bonus, excused absence, add or remove students")

    property var courseList: backend.myCourses()
    property var numbers: []
    property var rows: []
    property var matches: []

    function loadNumbers() {
        numbers = courseBox.currentValue !== undefined ? backend.sessionNumbers(courseBox.currentValue) : []
        numberBox.currentIndex = numbers.length - 1
        loadRows()
    }
    function loadRows() {
        rows = (courseBox.currentValue !== undefined && numberBox.currentValue !== undefined)
               ? backend.sessionRecords(courseBox.currentValue, numberBox.currentValue) : []
        findMatches()
    }
    // Students of the course who are not in this lecture, matching the search box
    function findMatches() {
        matches = (addField.text.trim() !== "" && numberBox.currentValue !== undefined)
                  ? backend.studentsToAdd(courseBox.currentValue, numberBox.currentValue, addField.text) : []
    }
    // result is "" when it worked, or an error message
    function show(result, okText) {
        if (result !== "") Theme.toast(Theme.t(result), false)
        else if (okText !== "") Theme.toast(Theme.t(okText), true)
        loadRows()
    }
    function addStudent(id) {
        var result = backend.addToLecture(courseBox.currentValue, numberBox.currentValue, id)
        if (result === "") addField.text = ""
        show(result, "Student added")
    }
    // The + button: the typed ID, or the only student that matches the search
    function addTyped() {
        if (matches.length === 1) addStudent(matches[0].id)
        else addStudent(addField.text)
    }
    Component.onCompleted: loadNumbers()

    Row {
        id: top
        spacing: 16
        AppCombo {
            id: courseBox
            label: Theme.t("Course")
            width: 320
            model: page.courseList.map(function(c) { return { text: c.code + " - " + c.name, value: c.code } })
            onActivated: page.loadNumbers()
        }
        AppCombo {
            id: numberBox
            label: Theme.t(backend.sessionType)
            width: 200
            model: page.numbers.map(function(n) { return { text: Theme.t(backend.sessionType) + " " + n, value: n } })
            onActivated: page.loadRows()
        }
    }

    // ----- Add a student (for example: absent with an excuse) -----
    Row {
        id: addRow
        visible: page.numbers.length > 0
        anchors.top: top.bottom
        anchors.topMargin: 18
        spacing: 8
        AppField {
            id: addField
            width: 420
            placeholder: Theme.t("Add a student: name or ID")
            icon: "search"
            onTextChanged: page.findMatches()
            onAccepted: page.addTyped()
        }
        AppButton {
            width: 48
            height: 48
            icon: "plus"
            onClicked: page.addTyped()
        }
    }

    // The students that match the search. Click one to add him
    Rectangle {
        id: matchList
        z: 10
        visible: page.matches.length > 0 && addField.field.activeFocus
        anchors.top: addRow.bottom
        anchors.topMargin: 6
        x: addRow.x
        width: 420
        height: matchColumn.height + 12
        radius: 12
        color: Theme.surface
        border.width: 1
        border.color: Theme.border

        Column {
            id: matchColumn
            x: 6; y: 6
            width: parent.width - 12
            Repeater {
                model: page.matches
                delegate: Rectangle {
                    required property var modelData
                    width: matchColumn.width
                    height: 42
                    radius: 8
                    color: matchMouse.containsMouse ? Theme.redSoft : "transparent"
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        x: 12
                        text: modelData.name + "   " + modelData.id
                        color: matchMouse.containsMouse ? Theme.redText : Theme.text
                        font.family: Theme.font
                        font.pixelSize: 14
                    }
                    MouseArea {
                        id: matchMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.addStudent(modelData.id)
                    }
                }
            }
        }
    }

    Text {
        visible: page.numbers.length === 0
        anchors.centerIn: parent
        text: Theme.t("No sessions yet for this course.")
        color: Theme.muted
        font.family: Theme.font
        font.pixelSize: 15
    }
    Text {
        visible: page.numbers.length > 0 && page.rows.length === 0
        anchors.centerIn: parent
        text: Theme.t("No one attended this") + " " + Theme.t(backend.sessionType) + "."
        color: Theme.muted
        font.family: Theme.font
        font.pixelSize: 15
    }

    GridView {
        anchors.top: addRow.bottom
        anchors.topMargin: 18
        anchors.bottom: parent.bottom
        width: parent.width
        clip: true
        cellWidth: width / 2
        cellHeight: 92
        model: page.rows
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar {}

        delegate: Item {
            id: cell
            required property var modelData
            width: GridView.view.cellWidth
            height: GridView.view.cellHeight

            function changeBonus(step) {
                var newBonus = cell.modelData.bonus + step
                if (newBonus < 0 || newBonus > 5) return
                page.show(backend.setLectureBonus(courseBox.currentValue, numberBox.currentValue, cell.modelData.id, newBonus), "")
            }

            Card {
                anchors.fill: parent
                anchors.margins: 8
                padding: 16
                radius: 18
                shadowSize: 0.6

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    width: parent.width - controls.width - 12
                    Text {
                        width: parent.width
                        text: cell.modelData.name
                        color: Theme.text
                        font.family: Theme.font
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }
                    Text {
                        text: cell.modelData.id
                        color: Theme.sub
                        font.family: Theme.font
                        font.pixelSize: 12
                    }
                }

                // [Excused]   - [star 2] +   [trash]
                Row {
                    id: controls
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    spacing: 6
                    LayoutMirroring.enabled: false

                    // Excused on / off: only for a student added by hand after closing
                    Rectangle {
                        visible: cell.modelData.addedLater === true
                        width: excusedText.implicitWidth + 24
                        height: 32
                        radius: 16
                        anchors.verticalCenter: parent.verticalCenter
                        color: cell.modelData.excused ? Theme.goldSoft : "transparent"
                        border.width: 1
                        border.color: cell.modelData.excused ? Theme.gold : (excusedMouse.containsMouse ? Theme.muted : Theme.border)
                        Text {
                            id: excusedText
                            anchors.centerIn: parent
                            text: Theme.t("Excused")
                            color: cell.modelData.excused ? Theme.gold : Theme.sub
                            font.family: Theme.font
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                        }
                        MouseArea {
                            id: excusedMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.show(backend.setExcused(courseBox.currentValue, numberBox.currentValue,
                                                                    cell.modelData.id, !cell.modelData.excused), "")
                        }
                        ToolTip.visible: excusedMouse.containsMouse
                        ToolTip.text: Theme.t("Absent with an excuse (counts as present)")
                        ToolTip.delay: 500
                    }

                    // Bonus: - [star 2] +   (not for an excused student)
                    Row {
                        spacing: 2
                        anchors.verticalCenter: parent.verticalCenter
                        opacity: cell.modelData.excused ? 0.35 : 1
                        enabled: !cell.modelData.excused

                        IconButton {
                            size: 32
                            icon: "minus"
                            tip: Theme.t("Remove bonus")
                            iconColor: Theme.muted
                            hoverColor: Theme.gold
                            anchors.verticalCenter: parent.verticalCenter
                            onClicked: cell.changeBonus(-1)
                        }
                        Rectangle {
                            width: 64; height: 36; radius: 18
                            color: cell.modelData.bonus > 0 ? Theme.goldSoft : Theme.surface2
                            border.width: 1
                            border.color: cell.modelData.bonus > 0 ? Theme.gold : Theme.border
                            anchors.verticalCenter: parent.verticalCenter
                            Row {
                                anchors.centerIn: parent
                                spacing: 4
                                Icon {
                                    name: "star"
                                    size: 14
                                    stroke: 2
                                    color: cell.modelData.bonus > 0 ? Theme.gold : Theme.muted
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                                Text {
                                    text: cell.modelData.bonus + "/5"
                                    color: cell.modelData.bonus > 0 ? Theme.gold : Theme.text
                                    font.family: Theme.font
                                    font.pixelSize: 14
                                    font.weight: Font.Bold
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }
                        }
                        IconButton {
                            size: 32
                            icon: "plus"
                            tip: Theme.t("Give bonus")
                            iconColor: Theme.gold
                            hoverColor: Theme.gold
                            anchors.verticalCenter: parent.verticalCenter
                            onClicked: cell.changeBonus(1)
                        }
                    }

                    // Remove the student from this lecture (he becomes absent)
                    IconButton {
                        size: 34
                        icon: "trash"
                        tip: Theme.t("Remove from this lecture")
                        iconColor: Theme.muted
                        anchors.verticalCenter: parent.verticalCenter
                        onClicked: page.show(backend.removeFromLecture(courseBox.currentValue, numberBox.currentValue,
                                                                       cell.modelData.id), "Student removed")
                    }
                }
            }
        }
    }
}
