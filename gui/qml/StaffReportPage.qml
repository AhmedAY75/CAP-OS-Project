import QtQuick
import QtQuick.Controls.Basic
import "."

// Admin: how many lectures and sections every doctor and TA gave
PageFrame {
    id: page
    title: Theme.t("Doctors and TAs attendance")
    subtitle: Theme.t("Lectures and sections given")

    property var list: backend.allCourses()
    readonly property int most: {
        var m = 1
        for (var i = 0; i < list.length; i++) m = Math.max(m, list[i].lectures, list[i].sections)
        return m
    }

    Text {
        visible: page.list.length === 0
        anchors.centerIn: parent
        text: Theme.t("No courses yet.")
        color: Theme.muted
        font.family: Theme.font
        font.pixelSize: 15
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
            width: ListView.view.width
            height: 240
            padding: 26
            radius: 22

            Column {
                anchors.fill: parent
                spacing: 18

                Row {
                    spacing: 10
                    Rectangle {
                        height: 28; width: b1.implicitWidth + 22; radius: 9; color: Theme.redSoft
                        anchors.verticalCenter: parent.verticalCenter
                        Text { id: b1; anchors.centerIn: parent; text: course.modelData.code; color: Theme.redText; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.Bold }
                    }
                    Text { text: course.modelData.name; color: Theme.text; font.family: Theme.font; font.pixelSize: 20; font.weight: Font.Bold; anchors.verticalCenter: parent.verticalCenter }
                }

                Repeater {
                    model: [
                        { who: "Doctor", name: course.modelData.doctor, count: course.modelData.lectures, label: "Lectures given" },
                        { who: "TA", name: course.modelData.ta, count: course.modelData.sections, label: "Sections given" }
                    ]
                    delegate: Row {
                        required property var modelData
                        width: parent.width
                        spacing: 16
                        Column {
                            width: 230
                            anchors.verticalCenter: parent.verticalCenter
                            Text { width: parent.width; text: modelData.name; color: Theme.text; font.family: Theme.font; font.pixelSize: 15; font.weight: Font.DemiBold; wrapMode: Text.WordWrap; maximumLineCount: 2; elide: Text.ElideRight }
                            Text { text: Theme.t(modelData.who); color: Theme.sub; font.family: Theme.font; font.pixelSize: 12 }
                        }
                        Rectangle {
                            width: parent.width - 230 - 200 - 32
                            height: 12; radius: 6
                            color: Theme.surface2
                            anchors.verticalCenter: parent.verticalCenter
                            Rectangle {
                                height: parent.height; radius: 6
                                color: modelData.who === "Doctor" ? Theme.red : (Theme.dark ? "#B8B8B8" : Theme.gray)
                                property bool ready: false
                                width: ready ? parent.width * modelData.count / page.most : 0
                                Component.onCompleted: ready = true
                                Behavior on width { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }
                            }
                        }
                        Row {
                            width: 200
                            spacing: 6
                            anchors.verticalCenter: parent.verticalCenter
                            CountText { value: modelData.count; font.pixelSize: 22; font.weight: Font.Bold }
                            Text {
                                text: Theme.t(modelData.label)
                                color: Theme.sub
                                font.family: Theme.font
                                font.pixelSize: 13
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 4
                            }
                        }
                    }
                }
            }
        }
    }
}
