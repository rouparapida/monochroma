
import QtQuick
import "../../../colors/currentTheme.js" as Theme

Item {
    id: root

    // public properties
    property alias text: input.text

    signal keyPressed(var event)

    // focus input and move cursor to the end
    function focusInput(): void {
        input.forceActiveFocus()
        input.cursorPosition = input.text.length
    }

    // search icon
    Text {
        id: searchIcon

        anchors {
            left: parent.left
            leftMargin: 8
            verticalCenter: parent.verticalCenter
        }

        text: ""
        color: Theme.colors.color1
        font.family: Theme.fonts.nerdFont
        font.pixelSize: 17
    }

    // input area
    Item {
        id: inputArea

        anchors {
            left: searchIcon.right
            leftMargin: 12
            right: parent.right
            rightMargin: 8
            top: parent.top
            bottom: parent.bottom
        }

        clip: true

        // placeholder text
        Text {
            anchors.verticalCenter: parent.verticalCenter

            visible: input.text.length === 0
            text: "Search applications..."
            color: Theme.colors.color8
            font.family: Theme.fonts.font
            font.pixelSize: 14
        }

        // text input
        TextInput {
            id: input

            anchors.fill: parent

            verticalAlignment: TextInput.AlignVCenter
            color: Theme.colors.color1
            selectionColor: Theme.colors.color6
            selectedTextColor: Theme.colors.color1

            // custom cursor
            cursorDelegate: Rectangle {
                width: 1
                color: Theme.colors.color1
            }

            font.family: Theme.fonts.font
            font.pixelSize: 14

            clip: true
            selectByMouse: true
            focus: false

            // forward keyboard events to the launcher
            Keys.priority: Keys.BeforeItem
            Keys.onPressed: function(event) {
                root.keyPressed(event)
            }
        }
    }
}
