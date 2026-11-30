import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Shapes
import "../../colors/currentTheme.js" as Theme

PanelWindow {
    id: root

    property var historyModel

    signal closeRequested()

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    margins {
        top: 0
        bottom: 0
        left: 0
        right: 0
    }

    color: "transparent"

    // outside click detection
    Item {
        anchors.fill: parent

        MouseArea {
            anchors.fill: parent
            onClicked: root.closeRequested()
        }

        // notification center panel
        Rectangle {
            id: centerBackground

            anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
                rightMargin: 0
            }

            width: 390
            height: Math.min(parent.height - 32, 780)

            radius: 0
            topLeftRadius: 18
            bottomLeftRadius: 18

            color: Theme.colors.color0

            // prevent clicks inside the panel from closing it
            MouseArea {
                anchors.fill: parent
                onClicked: mouse.accepted = true
            }

            // panel layout
            ColumnLayout {
                anchors {
                    fill: parent
                    margins: 16
                }

                spacing: 14

                // header
                RowLayout {
                    Layout.fillWidth: true

                    spacing: 12

                    // notification icon
                    Rectangle {
                        Layout.preferredWidth: 42
                        Layout.preferredHeight: 42

                        radius: 14

                        color: Theme.colors.color3

                        Text {
                            anchors.centerIn: parent

                            text: "󰂚"

                            color: Theme.colors.color11

                            font.family: Theme.fonts.nerdFont
                            font.pixelSize: 20
                        }
                    }

                    // title and count
                    ColumnLayout {
                        Layout.fillWidth: true

                        spacing: 3

                        Text {
                            text: "Notifications"

                            color: Theme.colors.color1

                            font.family: Theme.fonts.font
                            font.pixelSize: 17
                            font.weight: Font.DemiBold
                        }

                        Text {
                            text: root.historyModel
                                  ? root.historyModel.count + " notifications"
                                  : "0 notifications"

                            color: Theme.colors.color9

                            font.family: Theme.fonts.font
                            font.pixelSize: 11
                        }
                    }
                }

                // section label
                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: "RECENT"

                        color: Theme.colors.color9

                        font.family: Theme.fonts.font
                        font.pixelSize: 10
                        font.weight: Font.DemiBold

                        font.letterSpacing: 1
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Text {
                        text: "Clear all"

                        visible: root.historyModel
                                 && root.historyModel.count > 0

                        color: Theme.colors.color10
                        font.family: Theme.fonts.font
                        font.pixelSize: 11
                        font.weight: Font.Medium

                        MouseArea {
                            anchors.fill: parent

                            cursorShape: Qt.PointingHandCursor

                            onClicked: root.historyModel.clear()
                        }
                    }
                }

                // notification content
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    // empty state
                    Column {
                        anchors.centerIn: parent

                        spacing: 12

                        visible: !root.historyModel
                                || root.historyModel.count === 0

                        // empty icon
                        Rectangle {
                            width: 64
                            height: 64

                            radius: 16

                            color: Theme.colors.color3

                            anchors.horizontalCenter: parent.horizontalCenter

                            Text {
                                anchors.centerIn: parent

                                text: "󰂜"

                                color: Theme.colors.color8

                                font.family: Theme.fonts.nerdFont
                                font.pixelSize: 28
                            }
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter

                            text: "You're all caught up"

                            color: Theme.colors.color11

                            font.family: Theme.fonts.font
                            font.pixelSize: 14
                            font.weight: Font.Medium
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter

                            text: "New notifications will appear here"

                            color: Theme.colors.color9

                            font.family: Theme.fonts.font
                            font.pixelSize: 11
                        }
                    }

                    // notification history
                    ListView {
                        id: historyList

                        anchors.fill: parent

                        visible: root.historyModel
                                && root.historyModel.count > 0

                        clip: true

                        spacing: 8

                        model: root.historyModel

                        boundsBehavior: Flickable.StopAtBounds

                        ScrollBar.vertical: ScrollBar {
                            policy: ScrollBar.AsNeeded

                            width: 4

                            background: Rectangle {
                                color: "transparent"
                            }

                            contentItem: Rectangle {
                                radius: 2

                                color: Theme.colors.color8
                            }
                        }

                        delegate: Rectangle {
                            id: historyCard

                            required property string summary
                            required property string body
                            required property string appName
                            required property string time
                            required property int index

                            width: historyList.width
                            height: 90

                            radius: 12

                            color: Theme.colors.color2

                            border.width: 1
                            border.color: Theme.colors.color13

                            // notification content
                            ColumnLayout {
                                anchors {
                                    fill: parent

                                    leftMargin: 12
                                    rightMargin: 12
                                    topMargin: 10
                                    bottomMargin: 10
                                }

                                spacing: 6

                                // application and time
                                RowLayout {
                                    Layout.fillWidth: true

                                    spacing: 6

                                    Rectangle {
                                        width: 5
                                        height: 5

                                        radius: 3

                                        color: Theme.colors.color10

                                        Layout.alignment: Qt.AlignVCenter
                                    }

                                    Text {
                                        Layout.fillWidth: true

                                        text: historyCard.appName !== ""
                                              ? historyCard.appName
                                              : "Unknown application"

                                        color: Theme.colors.color9

                                        font.family: Theme.fonts.font
                                        font.pixelSize: 10
                                        font.weight: Font.Medium

                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        text: historyCard.time

                                        color: Theme.colors.color8

                                        font.family: Theme.fonts.font
                                        font.pixelSize: 10
                                    }
                                }

                                // notification summary
                                Text {
                                    Layout.fillWidth: true

                                    text: historyCard.summary

                                    color: Theme.colors.color12

                                    font.family: Theme.fonts.font
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold

                                    maximumLineCount: 2
                                    wrapMode: Text.Wrap

                                    elide: Text.ElideRight
                                }

                                // notification body
                                Text {
                                    Layout.fillWidth: true

                                    text: historyCard.body

                                    visible: text !== ""

                                    color: Theme.colors.color10

                                    font.family: Theme.fonts.font
                                    font.pixelSize: 11

                                    maximumLineCount: 2
                                    wrapMode: Text.Wrap

                                    elide: Text.ElideRight
                                }
                            }

                            // hover effect
                            Rectangle {
                                anchors.fill: parent

                                radius: parent.radius

                                color: Theme.colors.color4

                                opacity: cardMouse.containsMouse ? 0.25 : 0

                                MouseArea {
                                    id: cardMouse

                                    anchors.fill: parent

                                    hoverEnabled: true

                                    acceptedButtons: Qt.NoButton
                                }

                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: 140
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // panel border without right edge
            Shape {
                anchors.fill: parent

                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    fillColor: "transparent"
                    strokeColor: Theme.colors.color13
                    strokeWidth: 1

                    startX: centerBackground.width - 0.5
                    startY: 0.5

                    // top border
                    PathLine {
                        x: centerBackground.topLeftRadius
                        y: 0.5
                    }

                    // top-left corner
                    PathCubic {
                        x: 0.5
                        y: centerBackground.topLeftRadius

                        control1X: centerBackground.topLeftRadius * 0.45
                        control1Y: 0.5

                        control2X: 0.5
                        control2Y: centerBackground.topLeftRadius * 0.45
                    }

                    // left border
                    PathLine {
                        x: 0.5
                        y: centerBackground.height - centerBackground.bottomLeftRadius
                    }

                    // bottom-left corner
                    PathCubic {
                        x: centerBackground.bottomLeftRadius
                        y: centerBackground.height - 0.5

                        control1X: 0.5
                        control1Y: centerBackground.height - centerBackground.bottomLeftRadius * 0.45

                        control2X: centerBackground.bottomLeftRadius * 0.45
                        control2Y: centerBackground.height - 0.5
                    }

                    // bottom border
                    PathLine {
                        x: centerBackground.width
                        y: centerBackground.height - 0.5
                    }
                }
            }
        }
    }
}