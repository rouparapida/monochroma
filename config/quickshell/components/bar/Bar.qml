import Quickshell
import QtQuick
import QtQuick.Shapes
import QtQuick.Layouts
import qs.components.bar.modules
import "../../colors/currentTheme.js" as Theme

PanelWindow {
    id: root 

    property int barH: 30
    property int horizonatalPadd: 12
    property int moduleSpc: 10

    anchors {top: true; left: true; right: true}
    margins {top: 0; left: 100; right: 100}
    implicitHeight: barH
    color: "transparent"

    // bar body
    Rectangle {
        id: bar

        anchors.fill: parent
        color: Theme.colors.color0
        radius: 0
        bottomLeftRadius: height / 2
        bottomRightRadius: height / 2

        // left modules
        RowLayout {
            id: leftM

            anchors {
                left: parent.left
                verticalCenter: parent.verticalCenter
                leftMargin: root.horizonatalPadd
            }

            spacing: root.moduleSpc

            Search {}

            Rectangle {
                width: 1
                height: 8
                color: Theme.colors.color6
            }

            Workspaces {}

            Rectangle {
                width: 1
                height: 8
                color: Theme.colors.color6
            }

            Tray {
                panelWindow: root
            }

        }

        // center modules
        RowLayout {
            id: centerM

            anchors.centerIn: parent
            spacing: root.moduleSpc

            Clock {}
        }

        // right modules
        RowLayout {
            id: rightM

            anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
                rightMargin: root.horizonatalPadd
            }

            spacing: root.moduleSpc

            Network {}
            Volume {}
            Notifications {}
            Battery {}

            Rectangle {
                width: 1
                height: 8
                color: Theme.colors.color6
            }

            Power {}

        }

        // custom border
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
                    y: bar.height - bar.bottomLeftRadius
                }

                // bottom-left curve
                PathCubic {
                    x: bar.bottomLeftRadius
                    y: bar.height - 0.5

                    control1X: 0.5
                    control1Y: bar.height
                            - bar.bottomLeftRadius
                            + bar.bottomLeftRadius * 0.5523
                            
                    control2X: bar.bottomLeftRadius
                            - bar.bottomLeftRadius * 0.5523

                    control2Y: bar.height - 0.5
                }

                // bottom edge
                PathLine {
                    x: bar.width - bar.bottomRightRadius
                    y: bar.height - 0.5
                }

                // bottom-right curve
                PathCubic {
                    x: bar.width - 0.5
                    y: bar.height - bar.bottomRightRadius

                    control1X: bar.width
                            - bar.bottomRightRadius
                            + bar.bottomRightRadius * 0.5523

                    control1Y: bar.height - 0.5
                    control2X: bar.width - 0.5

                    control2Y: bar.height
                            - bar.bottomRightRadius
                            + bar.bottomRightRadius * 0.5523
                }

                // right side
                PathLine {
                    x: bar.width - 0.5
                    y: 0.5
                }
            }
        }
    }
}