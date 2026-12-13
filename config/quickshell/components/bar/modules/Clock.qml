import Quickshell
import QtQuick
import "../../../colors/currentTheme.js" as Theme

Item {
    id: root

    implicitWidth: clockRow.implicitWidth
    implicitHeight: clockRow.implicitHeight

    Row {
        id: clockRow

        anchors.centerIn: parent
        spacing: 8

        // current time
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "hh:mm")
            color: Theme.colors.color1
            font.family: Theme.fonts.font
            font.pixelSize: 11
            font.bold: true
        }

        // current date
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "dddd, dd MMM yyyy")
            color: Theme.colors.color1
            font.family: Theme.fonts.font
            font.pixelSize: 11
            font.weight: Font.Medium
        }

        // pick current date
        SystemClock {
            id: clock
            precision: SystemClock.Minutes
        }
    }
}