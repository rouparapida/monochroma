import Quickshell
import QtQuick
import QtQuick.Shapes
import QtQuick.Layouts
import qs.components.bar.modules
import "../../colors/currentTheme.js" as Theme

PanelWindow {
    id: config

    property int barHeight: 30
    property int horizontalPadding: 12
    property int moduleSpacing: 10

    anchors {
        top: true
        left: true
        right: true
    }

    margins {
        top: 0
        left: 150
        right: 150
    }

    implicitHeight: barHeight
    color: "transparent"

    // bar body
    Rectangle {
        id: barBody

        anchors.fill: parent

        color: Theme.colors.color0

        radius: 0
        bottomLeftRadius: height / 2
        bottomRightRadius: height / 2

        // left modules
        RowLayout {
            id: leftModules

            anchors {
                left: parent.left
                verticalCenter: parent.verticalCenter
                leftMargin: config.horizontalPadding
            }

            spacing: config.moduleSpacing

            Search {}

            Rectangle {
                width: 1
                height: 14
                color: Theme.colors.color6
            }

            Workspaces {}

            Rectangle {
                width: 1
                height: 14
                color: Theme.colors.color6
            }

            Tray {
                panelWindow: config
            }
        }

        // center modules
        RowLayout {
            id: centerModules

            anchors.centerIn: parent

            spacing: config.moduleSpacing

            Clock {}
        }

        // right modules
        RowLayout {
            id: rightModules

            anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
                rightMargin: config.horizontalPadding
            }

            spacing: config.moduleSpacing

            Network {}

            Volume {}

            Notifications {}

            Battery {}

            Rectangle {
                width: 1
                height: 14
                color: Theme.colors.color6
            }

            Power {}
        }

        // bottom and side border
        Shape {
            anchors.fill: parent

            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                fillColor: "transparent"

                strokeColor: Theme.colors.color13
                strokeWidth: 1

                // start at the top-left
                startX: 0.5
                startY: 0.5

                // left side
                PathLine {
                    x: 0.5
                    y: barBody.height - barBody.bottomLeftRadius
                }

                // bottom-left curve
                PathCubic {
                    x: barBody.bottomLeftRadius
                    y: barBody.height - 0.5

                    control1X: 0.5
                    control1Y: barBody.height
                            - barBody.bottomLeftRadius
                            + barBody.bottomLeftRadius * 0.5523

                    control2X: barBody.bottomLeftRadius
                            - barBody.bottomLeftRadius * 0.5523

                    control2Y: barBody.height - 0.5
                }

                // bottom edge
                PathLine {
                    x: barBody.width - barBody.bottomRightRadius
                    y: barBody.height - 0.5
                }

                // bottom-right curve
                PathCubic {
                    x: barBody.width - 0.5
                    y: barBody.height - barBody.bottomRightRadius

                    control1X: barBody.width
                            - barBody.bottomRightRadius
                            + barBody.bottomRightRadius * 0.5523

                    control1Y: barBody.height - 0.5

                    control2X: barBody.width - 0.5

                    control2Y: barBody.height
                            - barBody.bottomRightRadius
                            + barBody.bottomRightRadius * 0.5523
                }

                // right side
                PathLine {
                    x: barBody.width - 0.5
                    y: 0.5
                }
            }
        }
    }
}