import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "."

// Doctor / TA: the Operating Systems demo.
// 3 demos at the top, and the Log (PIDs, Thread IDs, lock acquired / released) below
PageFrame {
    id: page
    objectName: "osDemo"
    title: Theme.t("OS Demo")
    subtitle: Theme.t("Processes, threads, mutex and the log")

    property var courseList: backend.myCourses()
    property bool busy: false
    property var race: backend.raceResult()

    // Starts one demo. The C++ side runs it in a background thread
    function run(demo, courseCode) {
        var error = backend.runOsDemo(demo, courseCode)
        if (error !== "") Theme.toast(Theme.t(error), false)
        else busy = true
    }

    // Every 0.2 seconds: add the new log lines and check if the demo finished
    Timer {
        interval: 200
        running: true
        repeat: true
        onTriggered: {
            var lines = backend.osLogLines(logModel.count)
            for (var i = 0; i < lines.length; i++) logModel.append({ line: lines[i] })
            if (lines.length > 0) logView.positionViewAtEnd()
            var nowBusy = backend.osBusy()
            if (page.busy && !nowBusy) page.race = backend.raceResult()
            page.busy = nowBusy
        }
    }

    ListModel { id: logModel }

    // ----- The 3 demos -----
    RowLayout {
        id: demos
        width: parent.width
        height: 200
        spacing: 18

        Card {
            Layout.fillWidth: true
            Layout.fillHeight: true
            padding: 20
            Column {
                anchors.fill: parent
                spacing: 8
                Text { text: "1. " + Theme.t("Bonus calculator"); color: Theme.text; font.family: Theme.font; font.pixelSize: 17; font.weight: Font.Bold }
                Text { text: Theme.t("Child process + pipes"); color: Theme.sub; font.family: Theme.font; font.pixelSize: 13 }
                AppCombo {
                    id: courseBox
                    width: parent.width
                    model: page.courseList.map(function(c) { return { text: c.code + " - " + c.name, value: c.code } })
                }
            }
            AppButton {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 40
                text: Theme.t("Run")
                icon: "play"
                busy: page.busy
                onClicked: page.run(1, courseBox.currentValue === undefined ? "" : courseBox.currentValue)
            }
        }

        Card {
            Layout.fillWidth: true
            Layout.fillHeight: true
            padding: 20
            Column {
                anchors.fill: parent
                spacing: 8
                Text { text: "2. " + Theme.t("Attendance threads"); color: Theme.text; font.family: Theme.font; font.pixelSize: 17; font.weight: Font.Bold }
                Text { width: parent.width; text: Theme.t("2 threads + mutex (open attendance)"); color: Theme.sub; font.family: Theme.font; font.pixelSize: 13; wrapMode: Text.WordWrap }
            }
            AppButton {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 40
                text: Theme.t("Run")
                icon: "play"
                busy: page.busy
                onClicked: page.run(2, "")
            }
        }

        Card {
            Layout.fillWidth: true
            Layout.fillHeight: true
            padding: 20
            Column {
                anchors.fill: parent
                spacing: 8
                Text { text: "3. " + Theme.t("Race condition test"); color: Theme.text; font.family: Theme.font; font.pixelSize: 17; font.weight: Font.Bold }
                Text { text: Theme.t("Without / with mutex"); color: Theme.sub; font.family: Theme.font; font.pixelSize: 13 }
                // The last results: red = wrong (without mutex), green = correct (with mutex)
                Row {
                    visible: page.race.without >= 0
                    spacing: 6
                    Text { text: page.race.without; color: page.race.without === page.race.expected ? Theme.green : Theme.redText; font.family: Theme.font; font.pixelSize: 15; font.weight: Font.Bold }
                    Text { text: "/"; color: Theme.sub; font.family: Theme.font; font.pixelSize: 15 }
                    Text { text: page.race.with; color: page.race.with === page.race.expected ? Theme.green : Theme.redText; font.family: Theme.font; font.pixelSize: 15; font.weight: Font.Bold }
                    Text { text: "(" + page.race.expected + ")"; color: Theme.muted; font.family: Theme.font; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
                }
            }
            AppButton {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 40
                text: Theme.t("Run")
                icon: "play"
                busy: page.busy
                onClicked: page.run(3, "")
            }
        }
    }

    // ----- The Log -----
    Card {
        anchors.top: demos.bottom
        anchors.topMargin: 18
        anchors.bottom: parent.bottom
        width: parent.width
        padding: 0
        radius: 22

        // Header: "Log" and the Clear button
        Rectangle {
            id: head
            width: parent.width
            height: 48
            radius: 22
            color: Theme.surface2
            Rectangle { width: parent.width; height: 22; anchors.bottom: parent.bottom; color: Theme.surface2 }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 24
                text: Theme.t("Log") + "  (" + logModel.count + ")"
                color: Theme.sub
                font.family: Theme.font
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }
            AppButton {
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                anchors.rightMargin: 12
                height: 34
                kind: "ghost"
                icon: "trash"
                text: Theme.t("Clear")
                enabled: !page.busy
                onClicked: {
                    backend.clearOsLog()
                    logModel.clear()
                }
            }
        }

        ListView {
            id: logView
            anchors.top: head.bottom
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 12
            clip: true
            model: logModel
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar {}

            // The log is always left to right (it is code output), also in Arabic
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true

            delegate: Row {
                id: logLine
                required property string line
                spacing: 6
                // "[PID 1234 | TID 5678]" in gray, then the message in its color
                readonly property int cut: line.indexOf("] ") + 1
                Text {
                    text: logLine.line.substring(0, logLine.cut)
                    color: Theme.muted
                    font.family: "Consolas"
                    font.pixelSize: 13
                }
                Text {
                    text: logLine.line.substring(logLine.cut + 1)
                    color: {
                        var t = logLine.line
                        if (t.indexOf("lock acquired") !== -1 || t.indexOf("CORRECT") !== -1) return Theme.green
                        if (t.indexOf("lock released") !== -1) return Theme.sub
                        if (t.indexOf("RACE CONDITION") !== -1) return Theme.redText
                        return Theme.text
                    }
                    font.family: "Consolas"
                    font.pixelSize: 13
                }
            }
        }
    }
}
