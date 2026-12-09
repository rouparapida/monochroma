
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Services.Mpris
import QtQuick
import QtQuick.Layouts
import "../../colors/currentTheme.js" as Theme

PanelWindow {
    id: root

    // panel settings
    property int panelWidth: 320
    property int panelHeight: 460
    property int panelLeftMargin: 10
    property int panelTopMargin: 10

    // player state
    property real displayPosition: 0

    readonly property var players: Mpris.players.values

    // prioritize the currently playing player
    readonly property var player: {
        var availablePlayers = root.players

        for (var i = 0; i < availablePlayers.length; i++) {
            if (availablePlayers[i].isPlaying)
                return availablePlayers[i]
        }

        return availablePlayers.length > 0
            ? availablePlayers[0]
            : null
    }

    readonly property bool hasArtwork:
        root.player !== null && root.player.trackArtUrl !== ""

    // calculate progress percentage
    readonly property real progressRatio:
        root.player
        && root.player.positionSupported
        && root.player.lengthSupported
        && root.player.length > 0
        ? Math.max(
            0,
            Math.min(1, root.displayPosition / root.player.length)
        )
        : 0

    visible: false
    color: "transparent"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    margins {
        top: 0
        bottom: 0
        left: 0
        right: 0
    }

    WlrLayershell.layer: WlrLayer.Overlay

    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    // format playback time
    function formatTime(seconds) {
        var total = Math.max(0, Math.floor(seconds || 0))
        var minutes = Math.floor(total / 60)
        var remaining = total % 60

        return minutes + ":" + (remaining < 10 ? "0" : "") + remaining
    }

    // update position when player changes
    onPlayerChanged: {
        displayPosition = player && player.positionSupported
            ? player.position
            : 0
    }

    // update playback position
    Timer {
        interval: 1000
        repeat: true
        running: root.visible && root.player !== null && root.player.isPlaying
        triggeredOnStart: true

        onTriggered: {
            if (root.player && root.player.positionSupported) {
                root.player.positionChanged()
                root.displayPosition = root.player.position
            }
        }
    }

    // track updates
    Connections {
        target: root.player

        function onPostTrackChanged() {
            if (root.player && root.player.positionSupported)
                root.displayPosition = root.player.position
            else
                root.displayPosition = 0
        }

        function onPlaybackStateChanged() {
            if (root.player && root.player.positionSupported)
                root.displayPosition = root.player.position
        }
    }

    // ipc
    IpcHandler {
        target: "mediaPlayer"

        function toggle(): void {
            root.visible = !root.visible
        }

        function open(): void {
            root.visible = true
        }

        function close(): void {
            root.visible = false
        }
    }

    // background
    Item {
        anchors.fill: parent

        // close when clicking outside
        MouseArea {
            anchors.fill: parent

            onClicked: root.visible = false
        }

        // player panel
        Rectangle {
            id: panel

            anchors {
                left: parent.left
                top: parent.top
                leftMargin: root.panelLeftMargin
                topMargin: root.panelTopMargin
            }

            width: Math.max(
                1,
                Math.min(root.panelWidth, parent.width - 32)
            )

            height: Math.max(
                1,
                Math.min(root.panelHeight, parent.height - 32)
            )

            radius: 16

            color: Theme.colors.color0

            border.width: 1
            border.color: Theme.colors.color13

            // keep clicks inside the panel
            MouseArea {
                anchors.fill: parent
                onClicked: mouse.accepted = true
            }

            // main content
            ColumnLayout {
                anchors {
                    fill: parent
                    margins: 16
                }

                spacing: 12

                // header
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: "NOW PLAYING"

                        color: Theme.colors.color9

                        font.family: Theme.fonts.font
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Text {
                        text: root.player
                            ? root.player.identity
                            : "No player active"

                        color: Theme.colors.color8

                        font.family: Theme.fonts.font
                        font.pixelSize: 10

                        elide: Text.ElideRight
                    }
                }

                // album artwork
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 220

                    radius: 12

                    color: "transparent"

                    clip: true

                    Image {
                        id: cover

                        anchors.fill: parent

                        source: root.hasArtwork
                            ? root.player.trackArtUrl
                            : ""

                        visible: root.hasArtwork && status === Image.Ready

                        asynchronous: true
                        cache: true

                        fillMode: Image.PreserveAspectCrop
                    }

                    // artwork fallback
                    Text {
                        anchors.centerIn: parent

                        visible: !cover.visible

                        text: ""

                        color: Theme.colors.color7

                        font.family: Theme.fonts.nerdFont
                        font.pixelSize: 64
                    }
                }

                // track information
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    Text {
                        Layout.fillWidth: true

                        text: root.player
                            ? (root.player.trackTitle || "Unknown Title")
                            : "Nothing playing"

                        color: Theme.colors.color1

                        font.family: Theme.fonts.font
                        font.pixelSize: 17
                        font.weight: Font.DemiBold

                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }

                    Text {
                        Layout.fillWidth: true

                        text: root.player
                            ? (root.player.trackArtist || "Unknown Artist")
                            : "Nothing"

                        color: Theme.colors.color9

                        font.family: Theme.fonts.font
                        font.pixelSize: 13

                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }
                }

                // playback progress
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 5

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: root.player && root.player.positionSupported
                                ? root.formatTime(root.displayPosition)
                                : "0:00"

                            color: Theme.colors.color8

                            font.family: Theme.fonts.nerdFont
                            font.pixelSize: 10
                        }

                        Item {
                            Layout.fillWidth: true
                        }

                        Text {
                            text: root.player && root.player.lengthSupported
                                ? root.formatTime(root.player.length)
                                : "0:00"

                            color: Theme.colors.color8

                            font.family: Theme.fonts.nerdFont
                            font.pixelSize: 10
                        }
                    }

                    // visual progress indicator
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 4

                        radius: 2

                        color: Theme.colors.color4

                        Rectangle {
                            width: parent.width * root.progressRatio
                            height: parent.height

                            radius: 2

                            color: Theme.colors.color10
                        }
                    }
                }

                // playback controls
                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: 2

                    spacing: 28

                    Item {
                        Layout.fillWidth: true
                    }

                    // previous
                    Item {
                        Layout.preferredWidth: 36
                        Layout.preferredHeight: 42

                        Text {
                            anchors.centerIn: parent

                            text: "󰒮"

                            color: root.player && root.player.canGoPrevious
                                ? Theme.colors.color10
                                : Theme.colors.color6

                            font.family: Theme.fonts.nerdFont
                            font.pixelSize: 22
                        }

                        MouseArea {
                            anchors.fill: parent

                            enabled: root.player !== null
                                && root.player.canGoPrevious

                            cursorShape: Qt.PointingHandCursor

                            onClicked: root.player.previous()
                        }
                    }

                    // play / pause
                    Rectangle {
                        Layout.preferredWidth: 48
                        Layout.preferredHeight: 44

                        radius: 12

                        color: Theme.colors.color3

                        Text {
                            anchors.centerIn: parent

                            text: root.player && root.player.isPlaying
                                ? "󰏤"
                                : "󰐊"

                            color: Theme.colors.color1

                            font.family: Theme.fonts.nerdFont
                            font.pixelSize: 23
                        }

                        MouseArea {
                            anchors.fill: parent

                            enabled: root.player !== null
                                && root.player.canTogglePlaying

                            cursorShape: Qt.PointingHandCursor

                            onClicked: root.player.togglePlaying()
                        }
                    }

                    // next
                    Item {
                        Layout.preferredWidth: 36
                        Layout.preferredHeight: 42

                        Text {
                            anchors.centerIn: parent

                            text: "󰒭"

                            color: root.player && root.player.canGoNext
                                ? Theme.colors.color10
                                : Theme.colors.color6

                            font.family: Theme.fonts.nerdFont
                            font.pixelSize: 22
                        }

                        MouseArea {
                            anchors.fill: parent

                            enabled: root.player !== null
                                && root.player.canGoNext

                            cursorShape: Qt.PointingHandCursor

                            onClicked: root.player.next()
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }
                }
            }
        }
    }
}
