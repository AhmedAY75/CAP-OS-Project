import QtQuick
import "."

// Language and dark mode buttons (used on the login screen and the top bar)
Row {
    spacing: 6

    IconButton {
        icon: "globe"
        label: Theme.arabic ? "EN" : "ع"
        tip: Theme.arabic ? "English" : "العربية"
        onClicked: Theme.toggleLanguage()
    }

    IconButton {
        icon: Theme.dark ? "sun" : "moon"
        tip: Theme.dark ? Theme.t("Light mode") : Theme.t("Dark mode")
        onClicked: Theme.toggleDark()
    }
}
