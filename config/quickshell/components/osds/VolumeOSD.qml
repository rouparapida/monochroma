import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Widgets
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import "../../colors/currentTheme.js" as Theme

Scope {
    id: root

    property bool shouldShowOsd: false
    property bool volumeInitialized: false

    // track the default audio sink
    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    // listen for volume changes
    Connections {
        target: Pipewire.defaultAudioSink?.audio

        function onVolumeChanged() {
            if (!root.volumeInitialized) {
                root.volumeInitialized = true
                return
            }

            root.shouldShowOsd = true
            hideTimer.restart()
        }
    }

    // hide the OSD after two seconds
    Timer {
        id: hideTimer

        interval: 2000

        onTriggered: root.shouldShowOsd = false
    }

    // volume OSD window
    LazyLoader {
        active: root.shouldShowOsd

        PanelWindow {
            anchors.bottom: true
            anchors.left: true

            margins.bottom: 0
            margins.left: 450

            exclusiveZone: 0

            implicitWidth: 300
            implicitHeight: 40

            color: "transparent"
            mask: Region {}

            Rectangle {
                id: osdBackground

                anchors.fill: parent

                radius: 0
                topLeftRadius: height / 2
                topRightRadius: height / 2

                color: Theme.colors.color0

                RowLayout {
                    anchors {
                        fill: parent
                        leftMargin: 15
                        rightMargin: 15
                    }

                    spacing: 10

                    // volume icon
                    Text {
                        text: {
                            const audio = Pipewire.defaultAudioSink?.audio

                            if (!audio || audio.muted)
                                return ""

                            if (audio.volume <= 0.3)
                                return ""

                            if (audio.volume <= 0.7)
                                return ""

                            return ""
                        }

                        font.family: Theme.fonts.nerdFont
                        font.pixelSize: 22

                        color: Theme.colors.color1

                        verticalAlignment: Text.AlignVCenter
                    }

                    // volume level indicator
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0

                        implicitHeight: 6
                        radius: 20

                        color: Theme.colors.color6
                        clip: true

                        // current volume level
                        Rectangle {
                            anchors {
                                left: parent.left
                                top: parent.top
                                bottom: parent.bottom
                            }

                            width: parent.width * Math.max(
                                0,
                                Math.min(
                                    Pipewire.defaultAudioSink?.audio.volume ?? 0,
                                    1.0
                                )
                            )

                            radius: parent.radius

                            color: Theme.colors.color1
                        }
                    }
                }

                // top and side border
                Shape {
                    anchors.fill: parent

                    preferredRendererType: Shape.CurveRenderer

                    ShapePath {
                        fillColor: "transparent"

                        strokeColor: Theme.colors.color13
                        strokeWidth: 1

                        // start at bottom-left
                        startX: 0.5
                        startY: osdBackground.height - 0.5

                        // left side
                        PathLine {
                            x: 0.5
                            y: osdBackground.topLeftRadius
                        }

                        // top-left curve
                        PathCubic {
                            x: osdBackground.topLeftRadius
                            y: 0.5

                            control1X: 0.5
                            control1Y: osdBackground.topLeftRadius
                                    - osdBackground.topLeftRadius * 0.5523

                            control2X: osdBackground.topLeftRadius
                                    - osdBackground.topLeftRadius * 0.5523

                            control2Y: 0.5
                        }

                        // top edge
                        PathLine {
                            x: osdBackground.width
                                    - osdBackground.topRightRadius
                            y: 0.5
                        }

                        // top-right curve
                        PathCubic {
                            x: osdBackground.width - 0.5
                            y: osdBackground.topRightRadius

                            control1X: osdBackground.width
                                    - osdBackground.topRightRadius
                                    + osdBackground.topRightRadius * 0.5523

                            control1Y: 0.5

                            control2X: osdBackground.width - 0.5

                            control2Y: osdBackground.topRightRadius
                                    - osdBackground.topRightRadius * 0.5523
                        }

                        // right side
                        PathLine {
                            x: osdBackground.width - 0.5
                            y: osdBackground.height - 0.5
                        }
                    }
                }
            }
        }
    }
}