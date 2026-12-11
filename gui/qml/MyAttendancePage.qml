import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "."

// Student: attendance in every course, lectures and sections
PageFrame {
    id: page
    title: Theme.t("My attendance")
    subtitle: Theme.t("Lectures and sections, course by course")

    property var list: backend.myAttendance()

    Text {
        visible: page.list.length === 0
        anchors.centerIn: parent
        text: Theme.t("You have no courses.")
        color: Theme.sub
        font.family: Theme.font
        font.pixelSize: 16
    }

    ListView {
        anchors.fill: parent
        spacing: 18
        clip: true
        model: page.list
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar {}

        delegate: Card {
            id: course
            required property var modelData
            required property int index
            width: ListView.view.width
            height: 270
            padding: 26

            opacity: 0
            Component.onCompleted: fade.start()
            SequentialAnimation {
                id: fade
                PauseAnimation { duration: course.index * 90 }
                NumberAnimation { target: course; property: "opacity"; to: 1; duration: 400 }
            }

            Column {
                anchors.fill: parent
                spacing: 18

                Row {
                    spacing: 12
                    Rectangle {
                        height: 28
                        width: codeText.implicitWidth + 22
                        radius: 9
                        color: Theme.redSoft
                        anchors.verticalCenter: parent.verticalCenter
                        Text {
                            id: codeText
                            anchors.centerIn: parent
                            text: course.modelData.code
                            color: Theme.redText
                            font.family: Theme.font
                            font.pixelSize: 13
                            font.weight: Font.Bold
                        }
                    }
                    Text {
                        text: course.modelData.name
                        color: Theme.text
                        font.family: Theme.font
                        font.pixelSize: 20
                        font.weight: Font.Bold
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                RowLayout {
                    width: parent.width
                    spacing: 24

                    Repeater {
                        model: [
                            { title: "Lectures", empty: "No lectures yet", data: course.modelData.lectures },
                            { title: "Sections", empty: "No sections yet", data: course.modelData.sections }
                        ]
                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: 180
                            radius: 18
                            color: Theme.surface2

                            Row {
                                anchors.fill: parent
                                anchors.margins: 18
                                spacing: 20

                                ProgressRing {
                                    size: 110
                                    attended: modelData.data.attended
                                    total: modelData.data.total
                                    color: modelData.title === "Lectures" ? Theme.red : (Theme.dark ? "#B8B8B8" : Theme.gray)
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Column {
                                    width: parent.width - 130
                                    spacing: 10
                                    anchors.verticalCenter: parent.verticalCenter
                                    Text {
                                        text: Theme.t(modelData.title)
                                        color: Theme.text
                                        font.family: Theme.font
                                        font.pixelSize: 17
                                        font.weight: Font.Bold
                                    }
                                    // Warning when the student missed 4 or more
                                    Rectangle {
                                        visible: modelData.data.absent >= 4
                                        height: 28
                                        width: warnRow.implicitWidth + 20
                                        radius: 14
                                        color: Theme.redSoft
                                        border.width: 1
                                        border.color: Theme.red
                                        Row {
                                            id: warnRow
                                            anchors.centerIn: parent
                                            spacing: 6
                                            Icon { name: "alert"; size: 15; stroke: 2.2; color: Theme.redText; anchors.verticalCenter: parent.verticalCenter }
                                            Text {
                                                text: Theme.t("Warning") + ": " + modelData.data.absent + " " + Theme.t("absences")
                                                color: Theme.redText
                                                font.family: Theme.font
                                                font.pixelSize: 12
                                                font.weight: Font.Bold
                                                anchors.verticalCenter: parent.verticalCenter
                                            }
                                        }
                                    }
                                    Text {
                                        visible: modelData.data.total === 0
                                        text: Theme.t(modelData.empty)
                                        color: Theme.muted
                                        font.family: Theme.font
                                        font.pixelSize: 13
                                    }
                                    // One small chip for every lecture / section
                                    Flow {
                                        width: parent.width
                                        spacing: 8
                                        Repeater {
                                            model: modelData.data.items
                                            delegate: Rectangle {
                                                id: chipBox
                                                required property var modelData
                                                height: 30
                                                width: chip.implicitWidth + 20
                                                radius: 15
                                                // green = present, gold = excused (counts as present), red = absent
                                                readonly property color ink: modelData.excused ? Theme.gold : (modelData.present ? Theme.green : Theme.redText)
                                                color: modelData.excused ? Theme.goldSoft : (modelData.present ? Theme.greenSoft : Theme.redSoft)
                                                Row {
                                                    id: chip
                                                    anchors.centerIn: parent
                                                    spacing: 5
                                                    Icon {
                                                        name: modelData.present ? "check" : "x"
                                                        size: 14
                                                        stroke: 2.4
                                                        color: chipBox.ink
                                                        anchors.verticalCenter: parent.verticalCenter
                                                    }
                                                    Text {
                                                        text: "#" + modelData.number
                                                              + (modelData.excused ? "  " + Theme.t("Excused")
                                                                 : (modelData.present && modelData.bonus > 0 ? "  +" + modelData.bonus : ""))
                                                        color: chipBox.ink
                                                        font.family: Theme.font
                                                        font.pixelSize: 12
                                                        font.weight: Font.DemiBold
                                                        anchors.verticalCenter: parent.verticalCenter
                                                    }
                                                }
                                                ToolTip.visible: chipMouse.containsMouse
                                                ToolTip.text: Theme.t(modelData.excused ? "Absent with an excuse (counts as present)"
                                                                      : (modelData.present ? "Present" : "Absent"))
                                                MouseArea { id: chipMouse; anchors.fill: parent; hoverEnabled: true }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
