import QtQuick
import QtQuick.Shapes

Shape {
    id: root

    property string edge: "top"

    property int thickness: 6
    property int wingWidth: 18
    property int wingHeight: 18

    property color color: "#0E0D0D"

    readonly property bool vertical:
        edge === "left" || edge === "right"

    readonly property real safeWingWidth:
        Math.min(wingWidth, width / 2)

    // dimensions are swapped for vertical edges
    width: vertical ? parent.height : parent.width
    height: vertical ? parent.width : parent.height

    anchors.centerIn: parent

    // rotate the original wing geometry
    transformOrigin: Item.Center

    rotation:
        edge === "bottom" ? 180 :
        edge === "left" ? -90 :
        edge === "right" ? 90 : 0

    antialiasing: true
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        fillColor: root.color
        strokeColor: "transparent"

        startX: 0
        startY: 0

        // top edge
        PathLine {
            x: root.width
            y: 0
        }

        // outer right edge
        PathLine {
            x: root.width
            y: root.height
        }

        // right wing
        PathCubic {
            x: root.width - root.safeWingWidth
            y: root.thickness

            control1X: root.width
            control1Y: root.thickness + root.wingHeight * 0.75

            control2X: root.width - root.safeWingWidth * 0.25
            control2Y: root.thickness
        }

        // central straight section
        PathLine {
            x: root.safeWingWidth
            y: root.thickness
        }

        // left wing
        PathCubic {
            x: 0
            y: root.height

            control1X: root.safeWingWidth * 0.25
            control1Y: root.thickness

            control2X: 0
            control2Y: root.thickness + root.wingHeight * 0.75
        }

        // close shape
        PathLine {
            x: 0
            y: 0
        }
    }
}