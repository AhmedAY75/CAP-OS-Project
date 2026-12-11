import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "."

// Home screen: greeting, numbers, and the big tile buttons of this user
Item {
    id: root
    property var stats: ({})
    property var warnings: []
    readonly property string role: backend.role

    function reload() {
        stats = backend.homeStats()
        warnings = backend.warnings()
    }
    Component.onCompleted: reload()
    StackView.onActivated: reload()

    function open(page) { root.StackView.view.push(Qt.createComponent(Qt.resolvedUrl(page))) }

    // The tiles of each kind of user (the same choices as the console menus)
    readonly property var tiles: {
        if (role === "Student") return [
            { icon: "qr",    title: "Enter attendance code", sub: "Type the code on the screen", page: "CodePage.qml", accent: true },
            { icon: "chart", title: "My attendance", sub: "Lectures and sections, course by course", page: "MyAttendancePage.qml" },
            { icon: "user",  title: "My profile", sub: "Your university data", page: "ProfilePage.qml" },
            { icon: "lock",  title: "Change password", sub: "Keep your account safe", page: "PasswordPage.qml" }
        ]
        if (role === "Admin") return [
            { icon: "book",  title: "Courses", sub: "Add and delete courses and times", page: "CoursesPage.qml", accent: true },
            { icon: "chart", title: "Doctors and TAs attendance", sub: "Lectures and sections given", page: "StaffReportPage.qml" },
            { icon: "users", title: "Students", sub: "All the students of the university", page: "StudentsPage.qml" },
            { icon: "lock",  title: "Change password", sub: "Keep your account safe", page: "PasswordPage.qml" }
        ]
        return [
            { icon: "qr",    title: "Attendance", sub: "Start, follow and close the attendance", page: "AttendancePage.qml", accent: true },
            { icon: "chart", title: "Course report", sub: "Who attended and how many times", page: "ReportPage.qml" },
            { icon: "edit",  title: "Attendance grades", sub: "Bonus, excused absence, add or remove students", page: "GradesPage.qml" },
            { icon: "book",  title: "My courses", sub: "Your courses and times", page: "MyCoursesPage.qml" },
            { icon: "lock",  title: "Change password", sub: "Keep your account safe", page: "PasswordPage.qml" }
        ]
    }

    // The three numbers at the top
    readonly property var statCards: {
        if (role === "Student") return [
            { icon: "book", label: "Courses", value: stats.a || 0, suffix: "" },
            { icon: "check", label: "Times attended", value: stats.b || 0, suffix: "" },
            { icon: "chart", label: "Attendance rate", value: stats.c || 0, suffix: "%" }
        ]
        if (role === "Admin") return [
            { icon: "users", label: "Students", value: stats.a || 0, suffix: "" },
            { icon: "book", label: "Courses", value: stats.b || 0, suffix: "" },
            { icon: "calendar", label: "Lectures and sections", value: stats.c || 0, suffix: "" }
        ]
        return [
            { icon: "book", label: "Courses", value: stats.a || 0, suffix: "" },
            { icon: "calendar", label: backend.sessionType === "Lecture" ? "Lectures given" : "Sections given", value: stats.b || 0, suffix: "" },
            { icon: "users", label: "Present now", value: stats.c || 0, suffix: "" }
        ]
    }

    function greeting() {
        var hour = new Date().getHours()
        if (hour < 12) return Theme.t("Good morning")
        if (hour < 17) return Theme.t("Good afternoon")
        return Theme.t("Good evening")
    }

    Flickable {
        anchors.fill: parent
        contentHeight: column.height + 64
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar {}

        Column {
            id: column
            width: Math.min(root.width - 64, 1100)
            anchors.horizontalCenter: parent.horizontalCenter
            y: 36
            spacing: 26

            // ----- Greeting -----
            Column {
                width: parent.width
                spacing: 6
                Row {
                    spacing: 12
                    Text {
                        text: root.greeting() + "، "
                        visible: Theme.arabic
                        color: Theme.sub
                        font.family: Theme.font
                        font.pixelSize: 30
                    }
                    Text {
                        text: Theme.arabic ? backend.userName : root.greeting() + ", " + backend.userName
                        color: Theme.text
                        font.family: Theme.font
                        font.pixelSize: 30
                        font.weight: Font.Bold
                    }
                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        height: 28
                        width: roleText.implicitWidth + 24
                        radius: 14
                        color: Theme.redSoft
                        Text {
                            id: roleText
                            anchors.centerIn: parent
                            text: Theme.t(backend.role)
                            color: Theme.redText
                            font.family: Theme.font
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                        }
                    }
                }
                Text {
                    text: new Date().toLocaleDateString(Qt.locale(Theme.arabic ? "ar_EG" : "en_US"), "dddd, d MMMM yyyy")
                    color: Theme.sub
                    font.family: Theme.font
                    font.pixelSize: 15
                }
            }

            // ----- Numbers -----
            RowLayout {
                width: parent.width
                spacing: 18
                Repeater {
                    model: root.statCards
                    delegate: StatCard {
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: 96
                        icon: modelData.icon
                        label: Theme.t(modelData.label)
                        value: modelData.value
                        suffix: modelData.suffix
                    }
                }
            }

            // ----- Warnings for the student (4 absences or more in a course) -----
            Repeater {
                model: root.warnings
                delegate: Rectangle {
                    required property var modelData
                    width: column.width
                    height: 64
                    radius: 18
                    color: Theme.redSoft
                    border.width: 1
                    border.color: Theme.red

                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 20
                        spacing: 12
                        Icon {
                            name: "alert"
                            size: 24
                            stroke: 2.2
                            color: Theme.redText
                            anchors.verticalCenter: parent.verticalCenter
                            SequentialAnimation on scale {
                                loops: Animation.Infinite
                                NumberAnimation { to: 1.15; duration: 600 }
                                NumberAnimation { to: 1; duration: 600 }
                            }
                        }
                        Text {
                            text: Theme.t("Warning") + ":  " + Theme.t("You missed") + " " + modelData.absent + " "
                                  + Theme.t(modelData.type === "Lecture" ? "lectures in" : "sections in") + " " + modelData.course
                            color: Theme.redText
                            font.family: Theme.font
                            font.pixelSize: 16
                            font.weight: Font.Bold
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                    AppButton {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        height: 40
                        text: Theme.t("Show")
                        icon: "arrow"
                        onClicked: root.open("MyAttendancePage.qml")
                    }
                }
            }

            // ----- Banner when the doctor / TA has an open attendance -----
            Rectangle {
                visible: root.role !== "Student" && root.role !== "Admin" && root.stats.open === true
                width: parent.width
                height: 64
                radius: 18
                color: Theme.greenSoft
                border.width: 1
                border.color: Theme.green

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    spacing: 12
                    // A green dot that pulses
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
                        text: Theme.t("Attendance is open")
                        color: Theme.green
                        font.family: Theme.font
                        font.pixelSize: 16
                        font.weight: Font.Bold
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
                AppButton {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    height: 40
                    text: Theme.t("Open")
                    icon: "arrow"
                    onClicked: root.open("AttendancePage.qml")
                }
            }

            // ----- The big tile buttons -----
            GridLayout {
                width: parent.width
                columns: root.tiles.length === 4 ? 2 : 3
                rowSpacing: 18
                columnSpacing: 18

                Repeater {
                    model: root.tiles
                    delegate: Tile {
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true
                        Layout.preferredHeight: 188
                        // The first (red) tile is wider when there are 5 tiles
                        Layout.columnSpan: (root.tiles.length === 5 && index === 0) ? 2 : 1
                        order: index
                        icon: modelData.icon
                        title: Theme.t(modelData.title)
                        subtitle: Theme.t(modelData.sub)
                        accent: modelData.accent === true
                        onClicked: root.open(modelData.page)
                    }
                }
            }
        }
    }
}
