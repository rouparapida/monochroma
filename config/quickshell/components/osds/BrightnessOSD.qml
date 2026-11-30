import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import "../../colors/currentTheme.js" as Theme

Scope {
    id: root

    property real currentBrightness: 0
    property bool initialized: false
    property bool shouldShowOsd: false

    // monitor brightness changes
    Process {
        id: brightnessProcess

        command: ["brightnessctl", "-m"]

        stdout: StdioCollector {
            onStreamFinished: {
                const output = text.trim().split(",")

                if (output.length < 5)
                    return

                const percentage = parseInt(output[3], 10)

                if (isNaN(percentage))
                    return

                const newBrightness = percentage / 100

                if (!root.initialized) {
                    root.currentBrightness = newBrightness
                    root.initialized = true
                    return
                }

                if (root.currentBrightness !== newBrightness) {
                    root.currentBrightness = newBrightness
                    root.shouldShowOsd = true
                    hideTimer.restart()
                }
            }
        }
    }

    // poll brightness every 250ms
    Timer {
        interval: 250
        running: true
        repeat: true

        onTriggered: {
            if (!brightnessProcess.running)
                brightnessProcess.running = true
        }
    }

    // hide the OSD after two seconds
    Timer {
        id: hideTimer

        interval: 2000

        onTriggered: root.shouldShowOsd = false
    }

    // brightness OSD window
    LazyLoader {
        active: root.shouldShowOsd

        PanelWindow {
            anchors.bottom: true
            anchors.right: true

            margins.bottom: 0
            margins.right: 450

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
                        leftMargin: 10
                        rightMargin: 15
                    }

                    spacing: 10

                    // brightness icon
                    Text {
                        text: {
                            if (root.currentBrightness <= 0.01)
                                return "󰃞"

                            if (root.currentBrightness < 0.35)
                                return "󰃟"

                            if (root.currentBrightness < 0.75)
                                return "󰃠"

                            return "󰃠"
                        }

                        font.family: Theme.fonts.nerdFont
                        font.pixelSize: 22

                        color: Theme.colors.color1

                        verticalAlignment: Text.AlignVCenter
                    }

                    // brightness level indicator
                    Rectangle {
                        Layout.fillWidth: true

                        implicitHeight: 6
                        radius: 20

                        color: Theme.colors.color7

                        Rectangle {
                            anchors {
                                left: parent.left
                                top: parent.top
                                bottom: parent.bottom
                            }

                            implicitWidth: parent.width * root.currentBrightness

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