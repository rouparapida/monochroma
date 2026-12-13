
import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Shapes
import QtQuick.Layouts
import qs.components.bar.modules
import "../../colors/currentTheme.js" as Theme

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: root

        required property var modelData
        screen: modelData

        // geometry
        property real barHeight: 30
        property real wingHeight: 16
        property real wingWidth: 16

        // spacing
        property int horizontalPadd: 11
        property int moduleSpc: 4

        anchors {
            top: true
            left: true
            right: true
        }

        implicitHeight: barHeight + wingHeight

        exclusiveZone: barHeight
        color: "transparent"

        WlrLayershell.layer: WlrLayer.Top

        // bar shape
        Shape {
            id: barShape

            anchors.fill: parent
            antialiasing: true
            preferredRendererType: Shape.CurveRenderer

            // main body
            ShapePath {
                fillColor: Theme.colors.color0
                strokeColor: "transparent"

                startX: 0
                startY: 0

                PathLine {
                    x: root.width
                    y: 0
                }

                PathLine {
                    x: root.width
                    y: root.barHeight + root.wingHeight
                }

                // right wing
                PathCubic {
                    x: root.width - root.wingWidth
                    y: root.barHeight

                    control1X: root.width
                    control1Y: root.barHeight + root.wingHeight * 0.75

                    control2X: root.width - root.wingWidth * 0.25
                    control2Y: root.barHeight
                }

                PathLine {
                    x: root.wingWidth
                    y: root.barHeight
                }

                // left wing
                PathCubic {
                    x: 0
                    y: root.barHeight + root.wingHeight

                    control1X: root.wingWidth * 0.25
                    control1Y: root.barHeight

                    control2X: 0
                    control2Y: root.barHeight + root.wingHeight * 0.75
                }

                PathLine {
                    x: 0
                    y: 0
                }
            }
        }

        // module container
        Item {
            id: moduleLayer

            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
            }

            height: root.barHeight

            // left modules
            RowLayout {
                id: leftM

                anchors {
                    left: parent.left
                    verticalCenter: parent.verticalCenter
                    leftMargin: root.horizontalPadd
                }

                spacing: root.moduleSpc

                Capsule {Search {}}
                Capsule {Workspaces {}}
                Capsule {Player {}}
                
            }

            // center modules
            RowLayout {
                id: centerM

                anchors.centerIn: parent
                spacing: root.moduleSpc

                Capsule {Weather {}}
                Capsule {Clock {}}
            }

            // right modules
            RowLayout {
                id: rightM

                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                    rightMargin: root.horizontalPadd
                }

                spacing: root.moduleSpc

                Capsule {Tray {panelWindow: root}}
                Capsule {SystemUsage{}}
                Capsule {Items {}}
                Capsule {Power {}}
            }
        }
    }
}
