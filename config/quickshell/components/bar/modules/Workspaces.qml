import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../../../colors/currentTheme.js" as Theme

// workspaces module configuration
Row {
    id: root

    property int indicatorSize: 6
    property int indicatorHeight: 6
    property int indicatorSpacing: 10
    property int activeWidth: 28

    // find highest workspace id
    readonly property int dynamicMax: {
        let max = 10;
        const workspaces = Hyprland.workspaces.values;

        for (let i = 0; i < workspaces.length; i++) {
            if (workspaces[i].id > max)
                max = workspaces[i].id;
        }

        if (Hyprland.focusedWorkspace
                && Hyprland.focusedWorkspace.id > max) {
            max = Hyprland.focusedWorkspace.id;
        }

        return max;
    }

    spacing: indicatorSpacing

    // workspace module
    Repeater {
        model: root.dynamicMax

        delegate: Rectangle {
            id: indicator

            required property int index
            readonly property int workspaceId: index + 1

            readonly property var workspace: {
                const workspaces = Hyprland.workspaces.values;

                return workspaces.find(
                    ws => ws.id === workspaceId
                ) || null;
            }

            readonly property bool isFocused:
                Hyprland.focusedWorkspace !== null
                && Hyprland.focusedWorkspace !== undefined
                && Hyprland.focusedWorkspace.id === workspaceId

            readonly property bool isOccupied: workspace !== null

            anchors.verticalCenter: parent ? parent.verticalCenter : undefined
            
            // active workspace is a pill, inactives are circles
            width: isFocused ? root.activeWidth : root.indicatorSize
            height: isFocused ? root.indicatorHeight : root.indicatorSize
            radius: height / 2

            // active workspaces are white, the ones that have windows in are grey, and the inactive ones are darker grey
            color: {
                if (isFocused)
                    return Theme.colors.color1

                if (isOccupied)
                    return Theme.colors.color8

                return Theme.colors.color4
            }

            Behavior on width {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.OutCubic
                }
            }
        }
    }
}