
import QtQuick
import Quickshell
import "../../../colors/currentTheme.js" as Theme

Rectangle {
    id: root

    color: "transparent"

    implicitWidth: icon.implicitWidth + 2
    implicitHeight: icon.implicitHeight

    width: implicitWidth
    height: implicitHeight

    // icon
    Text {
        id: icon

        anchors.centerIn: parent

        text: ""

        color: Theme.colors.color1
        font.family: Theme.fonts.nerdFont
        font.pixelSize: 12
    }

    // invisible clickable area
    MouseArea {
        anchors.fill: parent
        z: 10

        cursorShape: Qt.PointingHandCursor

        onClicked: {
            Quickshell.execDetached([
                "qs",
                "ipc",
                "call",
                "appLauncher",
                "toggle",
            ])
        }
    }
}
