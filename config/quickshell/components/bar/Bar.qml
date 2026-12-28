import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

import qs.components.bar.modules
import qs.common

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

        // reserve space for the bar
        exclusionMode: ExclusionMode.Normal
        exclusiveZone: root.barHeight

        color: "transparent"

        WlrLayershell.layer: WlrLayer.Top

        focusable: false

        // shared concave geometry
        ConcaveCurves {
            id: barShape

            edge: "top"

            thickness: root.barHeight

            wingWidth: root.wingWidth
            wingHeight: root.wingHeight

            color: Theme.colors.color0

            z: 0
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

            z: 1

            // left modules
            RowLayout {
                id: leftM

                anchors {
                    left: parent.left
                    verticalCenter: parent.verticalCenter
                    leftMargin: root.horizontalPadd
                }

                spacing: root.moduleSpc

                Capsule {
                    Search {}
                }

                Capsule {
                    Workspaces {}
                }

                Capsule {
                    Player {}
                }
            }

            // center modules
            RowLayout {
                id: centerM

                anchors.centerIn: parent

                spacing: root.moduleSpc

                Capsule {
                    Weather {}
                }

                Capsule {
                    Clock {}
                }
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

                Capsule {
                    Tray {panelWindow: root}
                }

                Capsule {
                    SystemUsage {}
                }

                Capsule {
                    Items {}
                }

                Capsule {
                    Power {}
                }
            }
        }
    }
}