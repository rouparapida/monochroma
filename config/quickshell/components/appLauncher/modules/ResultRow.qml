
import Quickshell
import QtQuick
import QtQuick.Layouts
import "../../../colors/currentTheme.js" as Theme

Rectangle {
    id: root

    property var entry
    property bool selected: false

    property color foregroundColor: Theme.colors.color1
    property color selectedForegroundColor: Theme.colors.color0
    property color selectionColor: Theme.colors.color1

    property string fontFamily: Theme.fonts.font
    property string iconFontFamily: Theme.fonts.nerdFont

    signal hovered()
    signal activated()

    radius: 6
    color: selected ? root.selectionColor : "transparent"

    RowLayout {
        anchors {
            fill: parent
            leftMargin: 10
            rightMargin: 11
        }

        spacing: 11

        // application icon
        Image {
            Layout.preferredWidth: 21
            Layout.preferredHeight: 21
            Layout.alignment: Qt.AlignVCenter

            source: root.entry && root.entry.icon
                    ? Quickshell.iconPath(root.entry.icon, "application-x-executable")
                    : Quickshell.iconPath("application-x-executable")

            sourceSize.width: 84
            sourceSize.height: 84

            fillMode: Image.PreserveAspectFit
            mipmap: true
            antialiasing: true
            smooth: true
            asynchronous: true
        }

        // application name
        Text {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter

            text: root.entry
                  ? (root.entry.name || root.entry.id || "Unknown application")
                  : "Unknown application"

            color: root.selected
                   ? root.selectedForegroundColor
                   : root.foregroundColor

            font.family: root.fontFamily
            font.pixelSize: 12
            font.weight: Font.Medium

            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
        }

        // selected indicator
        Text {
            text: root.selected ? "↵" : ""

            color: root.selected
                   ? root.selectedForegroundColor
                   : root.foregroundColor

            font.family: root.fontFamily
            font.pixelSize: 12

            Layout.alignment: Qt.AlignVCenter
        }
    }

    // mouse interaction
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onEntered: root.hovered()
        onClicked: root.activated()
    }
}
