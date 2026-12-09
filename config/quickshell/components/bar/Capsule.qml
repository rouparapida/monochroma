import QtQuick
import "../../colors/currentTheme.js" as Theme

Rectangle {
    id: root

    default property alias content: container.data

    property int capsuleHeight: 26
    property int capsuleRadius: height / 2
    property int horizontalPadding: 14

    implicitWidth: container.implicitWidth + horizontalPadding * 2
    implicitHeight: capsuleHeight

    radius: capsuleRadius
    color: Theme.colors.color0

    border.width: 1
    border.color: Theme.colors.color13

    Row {
        id: container

        anchors.centerIn: parent
        spacing: 8
    }
}