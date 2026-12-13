import QtQuick
import "../../colors/currentTheme.js" as Theme

Rectangle {
    id: root

    default property alias content: container.data

    property int capsuleHeight: 22
    property int capsuleRadius: capsuleHeight / 2
    property int horizontalPadding: 11

    implicitWidth: container.implicitWidth + horizontalPadding * 2
    implicitHeight: capsuleHeight

    width: implicitWidth
    height: implicitHeight

    radius: capsuleRadius
    color: Theme.colors.color3

    Row {
        id: container

        width: implicitWidth
        height: implicitHeight

        anchors.centerIn: parent

        spacing: 8
    }
}