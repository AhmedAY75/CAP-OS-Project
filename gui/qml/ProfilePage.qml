import QtQuick
import QtQuick.Layouts
import "."

// Student: university data
PageFrame {
    id: page
    title: Theme.t("My profile")
    subtitle: Theme.t("Your university data")

    property var p: backend.profile()

    Card {
        width: parent.width
        height: 420
        padding: 0
        radius: 28

        // Red band at the top
        Rectangle {
            id: band
            width: parent.width
            height: 120
            radius: 28
            color: Theme.red
            Rectangle { width: parent.width; height: 28; color: Theme.red; anchors.bottom: parent.bottom }
        }
        Item {
            anchors.fill: band
            clip: true
            Rectangle {
                width: 260; height: 260; radius: 130
                color: "#FFFFFF"; opacity: 0.08
                x: parent.width - 310; y: -150
            }
        }

        // Circle with the first letters of the name
        Rectangle {
            id: avatar
            width: 108; height: 108; radius: 54
            color: Theme.surface
            anchors.left: parent.left
            anchors.leftMargin: 40
            y: band.height - 54
            Rectangle {
                anchors.fill: parent
                anchors.margins: 6
                radius: width / 2
                color: Theme.redSoft
                Text {
                    anchors.centerIn: parent
                    text: {
                        var parts = (page.p.name || "").split(" ")
                        return ((parts[0] ? parts[0][0] : "") + (parts[1] ? parts[1][0] : "")).toUpperCase()
                    }
                    color: Theme.redText
                    font.family: Theme.font
                    font.pixelSize: 36
                    font.weight: Font.Bold
                }
            }
        }

        Column {
            anchors.left: avatar.right
            anchors.leftMargin: 20
            anchors.top: band.bottom
            anchors.topMargin: 12
            Text {
                text: page.p.name || ""
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 26
                font.weight: Font.Bold
            }
            Text {
                text: page.p.id || ""
                color: Theme.sub
                font.family: Theme.font
                font.pixelSize: 15
            }
        }

        GridLayout {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 36
            columns: 3
            rowSpacing: 16
            columnSpacing: 16

            Repeater {
                model: [
                    { icon: "school", label: "College", value: page.p.college },
                    { icon: "book", label: "Major", value: page.p.major, wide: true },
                    { icon: "layers", label: "Level", value: page.p.level },
                    { icon: "users", label: "Lecture group", value: page.p.lectureGroup },
                    { icon: "users", label: "Section group", value: page.p.sectionGroup }
                ]
                delegate: Rectangle {
                    id: cellBox
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.columnSpan: modelData.wide ? 2 : 1
                    Layout.preferredHeight: 70
                    radius: 16
                    color: Theme.surface2
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 16
                        spacing: 12
                        Icon { name: modelData.icon; size: 22; color: Theme.redText; anchors.verticalCenter: parent.verticalCenter }
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            Text {
                                text: Theme.t(modelData.label)
                                color: Theme.sub
                                font.family: Theme.font
                                font.pixelSize: 12
                            }
                            Text {
                                text: modelData.value !== undefined ? String(modelData.value) : ""
                                color: Theme.text
                                font.family: Theme.font
                                font.pixelSize: 15
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                                width: cellBox.width - 70
                            }
                        }
                    }
                }
            }
        }
    }
}
