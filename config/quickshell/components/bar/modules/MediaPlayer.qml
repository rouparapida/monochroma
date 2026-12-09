import Quickshell
import Quickshell.Services.Mpris
import QtQuick
import "../../../colors/currentTheme.js" as Theme

Item {
    id: root

    property int maxTitleWidth: 250

    readonly property var activePlayer: {
        const players = Mpris.players.values;

        return players.find(player =>
            player.isPlaying && player.trackTitle !== ""
        ) ?? players.find(player =>
            player.trackTitle !== ""
        ) ?? null;
    }

    implicitWidth: playerRow.implicitWidth
    implicitHeight: playerRow.implicitHeight

    Row {
        id: playerRow

        anchors.centerIn: parent
        spacing: 8

        // music emoji
        Text {
            text: ""
            color: root.activePlayer
                ? Theme.colors.color1
                : Theme.colors.color7
            font.pixelSize: 11
            font.family: Theme.fonts.nerdFont
            verticalAlignment: Text.AlignVCenter
        }

        // current track title
        Text {
            id: titleText

            anchors.verticalCenter: parent.verticalCenter

            width: Math.min(implicitWidth, root.maxTitleWidth)

            text: root.activePlayer
                ? root.activePlayer.trackTitle
                : "Nothing playing"

            color: root.activePlayer
                ? Theme.colors.color1
                : Theme.colors.color7

            font.family: Theme.fonts.font
            font.pixelSize: 11
            font.weight: Font.Medium

            elide: Text.ElideRight
        }
    }

    // opens the media player terminal
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            Quickshell.execDetached([
                "qs",
                "ipc",
                "call",
                "mediaPlayer",
                "toggle"
            ])
        }
    }
}