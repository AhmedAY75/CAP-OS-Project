import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Dialogs
import QtCore
import "."

// Doctor / TA: every student of the course and how many times he attended
PageFrame {
    id: page
    title: Theme.t("Course report")
    subtitle: Theme.t("Who attended and how many times")

    property var courseList: backend.myCourses()
    property var report: ({})
    property string search: ""

    // The order of the table: "best" (most bonus, then most attended), "id" or "name".
    // Click ID or Name to sort by it (click again to reverse). Click Bonus or Attended for "best"
    property string sortKey: "best"
    property bool sortUp: true
    function sortBy(key) {
        if (key === "best") { sortKey = "best"; sortUp = true }
        else if (sortKey === key) sortUp = !sortUp
        else { sortKey = key; sortUp = true }
    }

    // A header you can click to sort the table. The arrow shows the column of the order
    component SortHead: Text {
        property string key: ""
        property bool active: page.sortKey === key || (key === "bonus" && page.sortKey === "best")
        property string arrow: !active ? "" : (key === "id" || key === "name" ? (page.sortUp ? "  ▲" : "  ▼") : "  ▼")
        color: active ? Theme.text : (sortMouse.containsMouse ? Theme.text : Theme.sub)
        font.family: Theme.font
        font.pixelSize: 13
        font.weight: Font.DemiBold
        MouseArea {
            id: sortMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: page.sortBy(parent.key === "id" || parent.key === "name" ? parent.key : "best")
        }
    }

    readonly property var shown: {
        var all = report.students || []
        var text = search.toLowerCase()
        var list = text === "" ? all.slice()
                               : all.filter(function(s) { return s.id.indexOf(text) !== -1 || s.name.toLowerCase().indexOf(text) !== -1 })
        var key = sortKey
        var dir = sortUp ? 1 : -1
        list.sort(function(a, b) {
            if (key === "id") return dir * a.id.localeCompare(b.id)
            if (key === "name") return dir * a.name.localeCompare(b.name)
            if (b.bonus !== a.bonus) return b.bonus - a.bonus
            if (b.attended !== a.attended) return b.attended - a.attended
            return a.name.localeCompare(b.name)
        })
        return list
    }
    readonly property int average: {
        var all = report.students || []
        if (all.length === 0 || !report.total) return 0
        var sum = 0
        for (var i = 0; i < all.length; i++) sum += all[i].attended
        return Math.round(sum * 100 / (all.length * report.total))
    }

    // The chart: how many students came to every lecture (or section)
    property var chart: []

    function load() {
        if (courseBox.currentValue === undefined) return
        report = backend.courseReport(courseBox.currentValue)

        var list = []
        var numbers = backend.sessionNumbers(courseBox.currentValue)
        for (var i = 0; i < numbers.length; i++) {
            var present = backend.sessionRecords(courseBox.currentValue, numbers[i]).length
            list.push({ number: numbers[i], present: present })
        }
        chart = list
    }
    Component.onCompleted: load()

    // Save window for the Excel file, e.g. SET213_Lectures.xlsx on the Desktop
    FileDialog {
        id: saveDialog
        title: Theme.t("Export to Excel")
        fileMode: FileDialog.SaveFile
        defaultSuffix: "xlsx"
        nameFilters: ["Excel (*.xlsx)"]
        currentFolder: StandardPaths.writableLocation(StandardPaths.DesktopLocation)
        onAccepted: {
            var result = backend.exportCourse(courseBox.currentValue, selectedFile.toString())
            if (result === "") Theme.toast(Theme.t("Saved to Excel file"), true)
            else Theme.toast(Theme.t(result), false)
        }
    }

    Column {
        id: top
        width: parent.width
        spacing: 18

        Row {
            spacing: 16
            AppCombo {
                id: courseBox
                label: Theme.t("Course")
                width: 320
                model: page.courseList.map(function(c) { return { text: c.code + " - " + c.name, value: c.code } })
                onActivated: page.load()
            }
            AppField {
                label: Theme.t("Search by name or ID")
                icon: "search"
                width: 320
                onTextChanged: page.search = text
            }
            AppButton {
                anchors.bottom: parent.bottom
                height: 48
                kind: "secondary"
                icon: "download"
                text: Theme.t("Export to Excel")
                enabled: courseBox.currentValue !== undefined
                onClicked: {
                    saveDialog.selectedFile = saveDialog.currentFolder + "/" + courseBox.currentValue + "_"
                                              + backend.sessionType + "s.xlsx"
                    saveDialog.open()
                }
            }
        }

        RowLayout {
            width: parent.width
            spacing: 18
            StatCard {
                Layout.fillWidth: true
                Layout.preferredHeight: 96
                icon: "calendar"
                label: Theme.t(backend.sessionType === "Lecture" ? "Lectures given" : "Sections given")
                value: page.report.total || 0
            }
            StatCard {
                Layout.fillWidth: true
                Layout.preferredHeight: 96
                icon: "users"
                label: Theme.t("Students")
                value: page.report.students ? page.report.students.length : 0
            }
            StatCard {
                Layout.fillWidth: true
                Layout.preferredHeight: 96
                icon: "chart"
                label: Theme.t("Average attendance")
                value: page.average
                suffix: "%"
            }
        }

        // ----- Bar chart: present students in every lecture / section -----
        Card {
            width: parent.width
            height: 210
            padding: 22

            Text {
                id: chartTitle
                text: Theme.t(backend.sessionType === "Lecture" ? "Present in every lecture" : "Present in every section")
                color: Theme.sub
                font.family: Theme.font
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }

            Text {
                visible: page.chart.length === 0
                anchors.centerIn: parent
                text: Theme.t(backend.sessionType === "Lecture" ? "No lectures yet" : "No sections yet")
                color: Theme.muted
                font.family: Theme.font
                font.pixelSize: 14
            }

            Row {
                id: bars
                anchors.top: chartTitle.bottom
                anchors.topMargin: 10
                anchors.bottom: parent.bottom
                width: parent.width
                spacing: 12
                // the biggest number of present students = the tallest bar
                readonly property int most: {
                    var m = 0
                    for (var i = 0; i < page.chart.length; i++) m = Math.max(m, page.chart[i].present)
                    return m
                }
                readonly property real barWidth: page.chart.length === 0 ? 0
                    : Math.min(70, (width - spacing * (page.chart.length - 1)) / page.chart.length)

                Repeater {
                    model: page.chart
                    delegate: Item {
                        id: bar
                        required property var modelData
                        required property int index
                        width: bars.barWidth
                        height: bars.height

                        // number on top, the bar, then "#1" under it
                        Text {
                            anchors.bottom: column.top
                            anchors.bottomMargin: 4
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: bar.modelData.present
                            color: Theme.text
                            font.family: Theme.font
                            font.pixelSize: 12
                            font.weight: Font.Bold
                        }
                        Rectangle {
                            id: column
                            anchors.bottom: label.top
                            anchors.bottomMargin: 6
                            width: parent.width
                            radius: 6
                            color: Theme.red
                            readonly property real full: bar.height - label.height - 30
                            property real grow: 0
                            height: bars.most === 0 ? 0 : full * grow * bar.modelData.present / bars.most
                            // the bars grow one after the other
                            SequentialAnimation on grow {
                                PauseAnimation { duration: bar.index * 80 }
                                NumberAnimation { from: 0; to: 1; duration: 700; easing.type: Easing.OutCubic }
                            }
                        }
                        Text {
                            id: label
                            anchors.bottom: parent.bottom
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "#" + bar.modelData.number
                            color: Theme.sub
                            font.family: Theme.font
                            font.pixelSize: 12
                        }
                    }
                }
            }
        }
    }

    Card {
        anchors.top: top.bottom
        anchors.topMargin: 18
        anchors.bottom: parent.bottom
        width: parent.width
        padding: 0
        radius: 22

        // Table header
        Rectangle {
            id: head
            width: parent.width
            height: 48
            radius: 22
            color: Theme.surface2
            Rectangle { width: parent.width; height: 22; anchors.bottom: parent.bottom; color: Theme.surface2 }
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 24
                anchors.rightMargin: 24
                spacing: 12
                SortHead { Layout.preferredWidth: 130; key: "id"; text: Theme.t("ID") + arrow }
                SortHead { Layout.fillWidth: true; key: "name"; text: Theme.t("Name") + arrow }
                Text { Layout.preferredWidth: 90; text: Theme.t("Group"); color: Theme.sub; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.DemiBold }
                SortHead { Layout.preferredWidth: 90; key: "bonus"; text: Theme.t("Bonus") + arrow }
                SortHead { Layout.preferredWidth: 260; key: "attended"; text: Theme.t("Attended") + (page.sortKey === "best" ? "  ▼" : "") }
            }
        }

        Text {
            visible: page.shown.length === 0
            anchors.centerIn: parent
            text: Theme.t("No students in this level.")
            color: Theme.muted
            font.family: Theme.font
            font.pixelSize: 14
        }

        ListView {
            anchors.top: head.bottom
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 8
            width: parent.width
            clip: true
            model: page.shown
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar {}

            delegate: Rectangle {
                id: line
                required property var modelData
                required property int index
                width: ListView.view.width
                height: 54
                color: lineMouse.containsMouse ? Theme.surface2 : "transparent"
                MouseArea { id: lineMouse; anchors.fill: parent; hoverEnabled: true }
                Rectangle { width: parent.width - 48; height: 1; color: Theme.border; anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 24
                    anchors.rightMargin: 24
                    spacing: 12
                    Text { Layout.preferredWidth: 130; text: line.modelData.id; color: Theme.sub; font.family: Theme.font; font.pixelSize: 14 }
                    Text { Layout.fillWidth: true; text: line.modelData.name; color: Theme.text; font.family: Theme.font; font.pixelSize: 14; font.weight: Font.DemiBold; elide: Text.ElideRight }
                    Text { Layout.preferredWidth: 90; text: line.modelData.group; color: Theme.sub; font.family: Theme.font; font.pixelSize: 14 }
                    // Total bonus of this student in all the lectures (or sections)
                    Item {
                        Layout.preferredWidth: 90
                        Layout.preferredHeight: 28
                        Rectangle {
                            visible: line.modelData.bonus > 0
                            width: bonusRow.implicitWidth + 18
                            height: 28
                            radius: 14
                            color: Theme.goldSoft
                            border.width: 1
                            border.color: Theme.gold
                            Row {
                                id: bonusRow
                                anchors.centerIn: parent
                                spacing: 4
                                Icon { name: "star"; size: 13; stroke: 2; color: Theme.gold; anchors.verticalCenter: parent.verticalCenter }
                                Text {
                                    text: "+" + line.modelData.bonus
                                    color: Theme.gold
                                    font.family: Theme.font
                                    font.pixelSize: 13
                                    font.weight: Font.Bold
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }
                        }
                        Text {
                            visible: line.modelData.bonus === 0
                            anchors.verticalCenter: parent.verticalCenter
                            text: "—"
                            color: Theme.muted
                            font.family: Theme.font
                            font.pixelSize: 14
                        }
                    }
                    Row {
                        Layout.preferredWidth: 260
                        spacing: 12
                        Rectangle {
                            width: 170; height: 8; radius: 4
                            color: Theme.surface2
                            anchors.verticalCenter: parent.verticalCenter
                            Rectangle {
                                height: parent.height
                                radius: 4
                                color: Theme.red
                                width: page.report.total ? parent.width * line.modelData.attended / page.report.total : 0
                                Behavior on width { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }
                            }
                        }
                        Text {
                            text: line.modelData.attended + " " + Theme.t("of") + " " + (page.report.total || 0)
                            color: Theme.text
                            font.family: Theme.font
                            font.pixelSize: 13
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }
        }
    }
}
