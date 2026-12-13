
import QtQuick
import "../../../colors/currentTheme.js" as Theme

Item {
    id: root

    property alias text: input.text
    signal keyPressed(var event)

    function focusInput(): void {
        input.forceActiveFocus()
        input.cursorPosition = input.text.length
    }

    // search field background
    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Theme.colors.color3
    }

    // search icon
    Text {
        id: searchIcon

        anchors {
            left: parent.left
            leftMargin: 11
            verticalCenter: parent.verticalCenter
        }

        text: ""
        color: Theme.colors.color9
        font.family: Theme.fonts.nerdFont
        font.pixelSize: 16
    }

    // input area
    Item {
        anchors {
            left: searchIcon.right
            leftMargin: 11
            right: parent.right
            rightMargin: 11
            top: parent.top
            bottom: parent.bottom
        }

        clip: true

        // placeholder
        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: input.text.length === 0
            text: "Search applications..."
            color: Theme.colors.color9
            font.family: Theme.fonts.font
            font.pixelSize: 13
        }

        // text input
        TextInput {
            id: input

            anchors.fill: parent
            verticalAlignment: TextInput.AlignVCenter
            color: Theme.colors.color1
            selectionColor: Theme.colors.color6
            selectedTextColor: Theme.colors.color1

            cursorDelegate: Rectangle {
                width: 1
                color: Theme.colors.color1
            }

            font.family: Theme.fonts.font
            font.pixelSize: 13
            clip: true
            selectByMouse: true
            focus: false

            Keys.priority: Keys.BeforeItem

            Keys.onPressed: function(event) {
                root.keyPressed(event)
            }
        }
    }
}
