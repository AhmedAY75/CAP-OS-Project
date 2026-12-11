import QtQuick
import QtQuick.Controls.Basic
import "."

// A drop-down list. model: a list of { text: ..., value: ... }
Column {
    id: root
    property string label: ""
    property alias model: combo.model
    property alias currentIndex: combo.currentIndex
    readonly property var currentValue: combo.currentIndex >= 0 && combo.model && combo.model.length > combo.currentIndex
                                        ? combo.model[combo.currentIndex].value : undefined
    signal activated()

    spacing: 6
    width: 260

    Text {
        visible: root.label !== ""
        text: root.label
        color: Theme.sub
        font.family: Theme.font
        font.pixelSize: 13
        font.weight: Font.DemiBold
    }

    ComboBox {
        id: combo
        width: parent.width
        height: 48
        textRole: "text"
        font.family: Theme.font
        font.pixelSize: 15
        onActivated: root.activated()

        background: Rectangle {
            radius: 12
            color: Theme.surface2
            border.width: combo.activeFocus || combo.popup.visible ? 2 : 1
            border.color: combo.activeFocus || combo.popup.visible ? Theme.red : (combo.hovered ? Theme.muted : Theme.border)
        }

        contentItem: Text {
            leftPadding: 14
            rightPadding: 40
            text: combo.displayText
            color: Theme.text
            font: combo.font
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignLeft
            elide: Text.ElideRight
        }

        indicator: Icon {
            name: "chevron"
            size: 18
            color: Theme.sub
            x: Theme.arabic ? 14 : combo.width - width - 14
            y: (combo.height - height) / 2
            rotation: combo.popup.visible ? 180 : 0
            Behavior on rotation { NumberAnimation { duration: 200 } }
        }

        delegate: ItemDelegate {
            id: item
            required property var modelData
            required property int index
            width: combo.width
            height: 42
            highlighted: combo.highlightedIndex === index
            contentItem: Text {
                text: item.modelData.text
                color: item.highlighted ? Theme.redText : Theme.text
                font.family: Theme.font
                font.pixelSize: 14
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
            }
            background: Rectangle {
                radius: 8
                color: item.highlighted ? Theme.redSoft : "transparent"
            }
        }

        popup: Popup {
            y: combo.height + 6
            width: combo.width
            implicitHeight: Math.min(contentItem.implicitHeight + 12, 320)
            padding: 6
            enter: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 150 } }
            contentItem: ListView {
                clip: true
                implicitHeight: contentHeight
                model: combo.popup.visible ? combo.delegateModel : null
                currentIndex: combo.highlightedIndex
            }
            background: Rectangle {
                radius: 12
                color: Theme.surface
                border.width: 1
                border.color: Theme.border
            }
        }
    }
}
