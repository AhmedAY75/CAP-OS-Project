import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "."

// Admin: all the students, with search
PageFrame {
    id: page
    title: Theme.t("Students")
    subtitle: Theme.t("All the students of the university")

    property var list: backend.allStudents("")

    Row {
        id: top
        spacing: 16
        AppField {
            label: Theme.t("Search by name or ID")
            icon: "search"
            width: 380
            onTextChanged: page.list = backend.allStudents(text)
        }
        Rectangle {
            anchors.bottom: parent.bottom
            height: 48
            width: countRow.implicitWidth + 32
            radius: 12
            color: Theme.redSoft
            Row {
                id: countRow
                anchors.centerIn: parent
                spacing: 6
                CountText { value: page.list.length; color: Theme.redText; font.pixelSize: 17; font.weight: Font.Bold }
                Text { text: Theme.t("students"); color: Theme.redText; font.family: Theme.font; font.pixelSize: 14; anchors.verticalCenter: parent.verticalCenter }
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
                Text { Layout.preferredWidth: 130; text: Theme.t("ID"); color: Theme.sub; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.DemiBold }
                Text { Layout.fillWidth: true; text: Theme.t("Name"); color: Theme.sub; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.DemiBold }
                Text { Layout.preferredWidth: 90; text: Theme.t("Level"); color: Theme.sub; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.DemiBold }
                Text { Layout.preferredWidth: 130; text: Theme.t("Lecture group"); color: Theme.sub; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.DemiBold }
                Text { Layout.preferredWidth: 130; text: Theme.t("Section group"); color: Theme.sub; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.DemiBold }
            }
        }

        Text {
            visible: page.list.length === 0
            anchors.centerIn: parent
            text: Theme.t("No students found.")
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
            model: page.list
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar {}

            delegate: Rectangle {
                id: line
                required property var modelData
                width: ListView.view.width
                height: 52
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
                    Text { Layout.preferredWidth: 90; text: line.modelData.level; color: Theme.sub; font.family: Theme.font; font.pixelSize: 14 }
                    Text { Layout.preferredWidth: 130; text: line.modelData.lectureGroup; color: Theme.sub; font.family: Theme.font; font.pixelSize: 14 }
                    Text { Layout.preferredWidth: 130; text: line.modelData.sectionGroup; color: Theme.sub; font.family: Theme.font; font.pixelSize: 14 }
                }
            }
        }
    }
}
