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
    property int panelHeight: 490
    property int panelLeftMargin: 10
    property int panelTopMargin: 10
    property real displayPosition: 0

    // active player selection
    readonly property var players: Mpris.players.values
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

    // normalized playback progress for visual display only
    readonly property real progressRatio: {
        if (!root.player
            || !root.player.positionSupported
            || !root.player.lengthSupported
            || root.player.length <= 0) {
            return 0
        }

        return Math.max(0, Math.min(1, root.displayPosition / root.player.length))
    }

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

    onPlayerChanged: {
        displayPosition = player && player.positionSupported
            ? player.position
            : 0
    }

    onVisibleChanged: {
        if (visible && player && player.positionSupported)
            displayPosition = player.position
    }

    // refresh playback position smoothly while playing
    FrameAnimation {
        running: root.visible
            && root.player !== null
            && root.player.isPlaying
            && root.player.positionSupported
            && root.player.lengthSupported
            && root.player.length > 0

        onTriggered: {
            if (root.player)
                root.player.positionChanged()
        }
    }

    // player signals
    Connections {
        target: root.player
        ignoreUnknownSignals: true

        function onPositionChanged() {
            if (root.player && root.player.positionSupported)
                root.displayPosition = root.player.position
        }

        function onPostTrackChanged() {
            root.displayPosition = root.player && root.player.positionSupported
                ? root.player.position
                : 0
        }

        function onPlaybackStateChanged() {
            if (root.player && root.player.positionSupported)
                root.displayPosition = root.player.position
        }
    }

    // ipc controls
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

    Item {
        anchors.fill: parent

        // close when clicking outside the panel
        MouseArea {
            anchors.fill: parent
            onClicked: root.visible = false
        }

        Rectangle {
            id: panel

            anchors {
                left: parent.left
                top: parent.top
                leftMargin: root.panelLeftMargin
                topMargin: root.panelTopMargin
            }

            width: Math.max(1, Math.min(root.panelWidth, parent.width - 32))
            height: Math.max(1, Math.min(root.panelHeight, parent.height - 32))

            radius: 20
            color: Theme.colors.color0
            border.width: 1
            border.color: Theme.colors.color13

            // keep clicks inside the panel
            MouseArea {
                anchors.fill: parent
                onClicked: mouse.accepted = true
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 12

                // header
                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 20
                    spacing: 8

                    Text {
                        text: "NOW PLAYING"
                        color: Theme.colors.color9
                        font.family: Theme.fonts.font
                        font.pixelSize: 10
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.1
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        Layout.maximumWidth: 126
                        Layout.preferredHeight: 22
                        Layout.preferredWidth: playerName.implicitWidth + 16
                        radius: 11
                        color: Theme.colors.color3

                        Text {
                            id: playerName
                            anchors.centerIn: parent
                            width: Math.min(110, implicitWidth)
                            text: root.player ? root.player.identity : "NO PLAYER"
                            color: Theme.colors.color8
                            font.family: Theme.fonts.font
                            font.pixelSize: 9
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                        }
                    }
                }

                // album artwork
                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 212
                    Layout.minimumHeight: 170
                    Layout.fillHeight: true

                    Rectangle {
                        width: Math.min(212, parent.width)
                        height: width
                        anchors.centerIn: parent
                        radius: 17
                        color: Theme.colors.color3
                        border.width: 1
                        border.color: Theme.colors.color5
                        clip: true

                        Image {
                            id: artwork
                            anchors.fill: parent
                            source: root.hasArtwork ? root.player.trackArtUrl : ""
                            asynchronous: true
                            cache: true
                            fillMode: Image.PreserveAspectCrop
                            visible: status === Image.Ready
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: artwork.status !== Image.Ready
                            text: ""
                            color: Theme.colors.color7
                            font.family: Theme.fonts.nerdFont
                            font.pixelSize: 58
                        }
                    }
                }

                // track information
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 5

                    Text {
                        Layout.fillWidth: true
                        text: root.player
                            ? (root.player.trackTitle || "Unknown Title")
                            : "Nothing playing"
                        color: Theme.colors.color1
                        font.family: Theme.fonts.font
                        font.pixelSize: 19
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }

                    Text {
                        Layout.fillWidth: true
                        text: root.player
                            ? (root.player.trackArtist || "Unknown Artist")
                            : "No active player"
                        color: Theme.colors.color9
                        font.family: Theme.fonts.font
                        font.pixelSize: 12
                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }
                }

                // playback progress - visual only
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 7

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

                    // simple progress indicator, with no mouse interaction
                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 10

                        Rectangle {
                            id: progressTrack
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            height: 4
                            radius: 2
                            color: Theme.colors.color4
                            clip: true

                            Rectangle {
                                width: progressTrack.width * root.progressRatio
                                height: progressTrack.height
                                radius: progressTrack.radius
                                color: Theme.colors.color10
                            }
                        }
                    }
                }

                // playback controls
                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 50
                    Layout.topMargin: 2
                    spacing: 18

                    Item {
                        Layout.fillWidth: true
                    }

                    // previous track
                    Rectangle {
                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 40
                        radius: 20
                        color: previousArea.containsMouse
                            ? Theme.colors.color3
                            : "transparent"
                        Behavior on color {
                            ColorAnimation { duration: 140 }
                        }
                        opacity: root.player && root.player.canGoPrevious ? 1 : 0.35

                        Text {
                            anchors.centerIn: parent
                            text: "󰒮"
                            color: Theme.colors.color10
                            font.family: Theme.fonts.nerdFont
                            font.pixelSize: 19
                        }

                        MouseArea {
                            id: previousArea
                            anchors.fill: parent
                            enabled: root.player !== null && root.player.canGoPrevious
                            hoverEnabled: true
                            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onClicked: root.player.previous()
                        }
                    }

                    // play / pause
                    Rectangle {
                        Layout.preferredWidth: 50
                        Layout.preferredHeight: 50
                        radius: 25
                        color: playArea.containsMouse
                            ? Theme.colors.color11
                            : Theme.colors.color10
                        Behavior on color {
                            ColorAnimation { duration: 140 }
                        }
                        opacity: root.player && root.player.canTogglePlaying ? 1 : 0.45

                        Text {
                            anchors.centerIn: parent
                            text: root.player && root.player.isPlaying ? "󰏤" : "󰐊"
                            color: Theme.colors.color0
                            font.family: Theme.fonts.nerdFont
                            font.pixelSize: 22
                        }

                        MouseArea {
                            id: playArea
                            anchors.fill: parent
                            enabled: root.player !== null && root.player.canTogglePlaying
                            hoverEnabled: true
                            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onClicked: root.player.togglePlaying()
                        }
                    }

                    // next track
                    Rectangle {
                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 40
                        radius: 20
                        color: nextArea.containsMouse
                            ? Theme.colors.color3
                            : "transparent"
                        Behavior on color {
                            ColorAnimation { duration: 140 }
                        }
                        opacity: root.player && root.player.canGoNext ? 1 : 0.35

                        Text {
                            anchors.centerIn: parent
                            text: "󰒭"
                            color: Theme.colors.color10
                            font.family: Theme.fonts.nerdFont
                            font.pixelSize: 19
                        }

                        MouseArea {
                            id: nextArea
                            anchors.fill: parent
                            enabled: root.player !== null && root.player.canGoNext
                            hoverEnabled: true
                            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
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
