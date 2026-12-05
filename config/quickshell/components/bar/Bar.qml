import Quickshell
import QtQuick
import QtQuick.Shapes
import QtQuick.Layouts
import qs.components.bar.modules
import "../../colors/currentTheme.js" as Theme

PanelWindow {
    id: root 

    property int barH: 28
    property int horizonatalPadd: 11
    property int moduleSpc: 11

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
        bottomLeftRadius: 16
        bottomRightRadius: 16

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