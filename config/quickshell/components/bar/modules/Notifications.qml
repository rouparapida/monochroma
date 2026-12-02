import QtQuick
import Quickshell
import "../../../colors/currentTheme.js" as Theme

Item {
    id: root

    implicitWidth: icon.implicitWidth
    implicitHeight: icon.implicitHeight

    // icon
    Text {
        id: icon
        
        anchors.centerIn: parent
        text: ""
        color: Theme.colors.color1
        font.family: Theme.fonts.nerdFont
        font.pixelSize: 12
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            Quickshell.execDetached([
                "qs",
                "ipc",
                "call",
                "notificationCenter",
                "toggle",
            ])
        }
    }
}
