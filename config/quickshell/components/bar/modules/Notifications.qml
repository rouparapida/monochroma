import QtQuick
import Quickshell
import "../../../colors/currentTheme.js" as Theme

Item {
    id: root

    implicitWidth: powerIcon.implicitWidth
    implicitHeight: powerIcon.implicitHeight

    // icon
    Text {
        id: powerIcon

        anchors.centerIn: parent
        text: ""
        font.family: Theme.fonts.nerdFont
        font.pixelSize: 12
        color: Theme.colors.color1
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
