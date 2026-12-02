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
    margins {top: 4; left: 150; right: 150}
    implicitHeight: barH
    color: "transparent"

    // bar body
    Rectangle {
        id: bar
        anchors.fill: parent
        color: Theme.colors.color0
        radius: height / 2
        border.width: 1
        border.color: Theme.colors.color13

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
    }
}