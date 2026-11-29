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
        left: 100
        right: 100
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
    }
}