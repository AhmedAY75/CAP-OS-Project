import QtQuick
import QtQuick.Controls.Basic
import "."

// Doctor / TA: the courses of this staff member and their times
PageFrame {
    id: page
    title: Theme.t("My courses")
    subtitle: Theme.t("Your courses and times")

    property var list: backend.myCourses()

    Text {
        visible: page.list.length === 0
        anchors.centerIn: parent
        text: Theme.t("You have no courses.")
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
            id: card
            required property var modelData
            width: ListView.view.width
            height: info.implicitHeight + padding * 2
            padding: 26

            Column {
                id: info
                width: parent.width
                spacing: 10

                Row {
                    spacing: 8
                    Rectangle {
                        height: 28
                        width: c1.implicitWidth + 22
                        radius: 9
                        color: Theme.redSoft
                        Text { id: c1; anchors.centerIn: parent; text: card.modelData.code; color: Theme.redText; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.Bold }
                    }
                    Rectangle {
                        height: 28
                        width: c2.implicitWidth + 22
                        radius: 9
                        color: Theme.surface2
                        Text { id: c2; anchors.centerIn: parent; text: Theme.t("Level") + " " + card.modelData.level; color: Theme.sub; font.family: Theme.font; font.pixelSize: 13; font.weight: Font.DemiBold }
                    }
                }
                Text {
                    text: card.modelData.name
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: 21
                    font.weight: Font.Bold
                }
                TimeChips {
                    width: parent.width
                    times: card.modelData.time
                }
            }

            // How many lectures (or sections) were given
            Row {
                anchors.top: parent.top
                anchors.right: parent.right
                spacing: 6
                CountText { value: card.modelData.given; font.pixelSize: 22; font.weight: Font.Bold }
                Text {
                    text: Theme.t(backend.sessionType === "Lecture" ? "Lectures given" : "Sections given")
                    color: Theme.sub
                    font.family: Theme.font
                    font.pixelSize: 14
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 4
                }
            }
        }
    }
}
