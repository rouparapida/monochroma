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
    property int moduleSpc: 3

    anchors {top: true; left: true; right: true}
    margins {top: 2; left: 0; right: 0}
    implicitHeight: barH
    color: "transparent"

    // bar body
    Rectangle {
        id: bar
        
        anchors.fill: parent
        color: "transparent"
        radius: height / 2

        // left modules
        RowLayout {
            id: leftM

            anchors {
                left: parent.left
                verticalCenter: parent.verticalCenter
                leftMargin: root.horizonatalPadd
            }

            spacing: root.moduleSpc

            Capsule {Workspaces {}}

            Capsule {MediaPlayer{}}
        }

        // center modules
        RowLayout {
            id: centerM

            anchors.centerIn: parent
            spacing: root.moduleSpc

            Capsule {Search {}}

            Capsule {Clock {}}

            Capsule {Notifications{}}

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

            Capsule {Tray {panelWindow: root}}

            Capsule {Items {}}

            Capsule {Power {}}
        }
    }
}