import Quickshell
import QtQuick

import qs.common
import "../../colors/currentTheme.js" as Theme

Variants {
    id: root

    // enabled edges
    property bool top: false
    property bool bottom: false
    property bool left: false
    property bool right: false

    // geometry
    property int thickness: 6
    property int wingWidth: 16
    property int wingHeight: 16

    // exclusive zone
    property int reservedSpace: 6

    // appearance
    property color borderColor: Theme.colors.color0

    // generate enabled edges for every screen
    model: {
        const instances = []
        const screens = Quickshell.screens

        for (let i = 0; i < screens.length; i++) {
            const currentScreen = screens[i]

            if (root.top)
                instances.push({
                    screen: currentScreen,
                    edge: "top"
                })

            if (root.bottom)
                instances.push({
                    screen: currentScreen,
                    edge: "bottom"
                })

            if (root.left)
                instances.push({
                    screen: currentScreen,
                    edge: "left"
                })

            if (root.right)
                instances.push({
                    screen: currentScreen,
                    edge: "right"
                })
        }

        return instances
    }

    // panel generator
    delegate: PanelWindow {
        id: panel

        required property var modelData

        readonly property string edge: modelData.edge

        readonly property bool horizontal:
            edge === "top" || edge === "bottom"

        readonly property int shapeDepth:
            root.thickness + root.wingHeight

        // screen
        screen: modelData.screen

        // geometry
        width: horizontal
            ? modelData.screen.width
            : shapeDepth

        height: horizontal
            ? shapeDepth
            : modelData.screen.height

        color: "transparent"

        // layer
        aboveWindows: true
        focusable: false

        // window exclusion
        exclusionMode: ExclusionMode.Normal
        exclusiveZone: root.reservedSpace

        // anchors
        anchors {
            top: edge === "top" || !horizontal
            bottom: edge === "bottom" || !horizontal

            left: edge === "left" || horizontal
            right: edge === "right" || horizontal
        }

        // concave geometry
        ConcaveCurves {
            edge: panel.edge

            thickness: root.thickness

            wingWidth: root.wingWidth
            wingHeight: root.wingHeight

            color: root.borderColor
        }
    }
}