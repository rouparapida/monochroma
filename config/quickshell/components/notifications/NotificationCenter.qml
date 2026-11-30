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

    // panel configuration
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

        // notification center background
        Rectangle {
            id: centerBackground

            anchors {
                bottom: parent.bottom
                right: parent.right
            }

            width: 400
            height: 520

            radius: 0
            topLeftRadius: 12

            color: Theme.colors.color0

            // prevent clicks inside the panel from closing it
            MouseArea {
                anchors.fill: parent
                onClicked: mouse.accepted = true
            }

            // center layout
            ColumnLayout {
                id: centerColumn

                anchors.fill: parent
                anchors.margins: 12

                spacing: 10

                // header
                RowLayout {
                    Layout.fillWidth: true

                    spacing: 8

                    Text {
                        Layout.fillWidth: true

                        text: "Notifications"

                        color: Theme.colors.color1

                        font.family: Theme.fonts.font
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Text {
                        text: "Clear all"

                        color: Theme.colors.color11

                        font.family: Theme.fonts.font
                        font.pixelSize: 11
                        font.weight: Font.Medium

                        visible: root.historyModel
                                 && root.historyModel.count > 0

                        MouseArea {
                            anchors.fill: parent

                            cursorShape: Qt.PointingHandCursor

                            onClicked: root.historyModel.clear()
                        }
                    }
                }

                // header separator
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1

                    color: Theme.colors.color5
                }

                // notification content
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    // empty history
                    Text {
                        anchors.centerIn: parent

                        visible: !root.historyModel
                                || root.historyModel.count === 0

                        text: "No notifications yet"

                        color: Theme.colors.color10

                        font.family: Theme.fonts.font
                        font.pixelSize: 12
                    }

                    // notification history
                    ListView {
                        id: historyList

                        anchors.fill: parent

                        visible: root.historyModel
                                && root.historyModel.count > 0

                        clip: true
                        spacing: 0

                        model: root.historyModel

                        boundsBehavior: Flickable.StopAtBounds

                        delegate: Item {
                            id: historyCard

                            required property string summary
                            required property string body
                            required property string appName
                            required property string time
                            required property int index

                            width: historyList.width
                            height: 88

                            // notification content
                            ColumnLayout {
                                anchors {
                                    fill: parent

                                    leftMargin: 10
                                    rightMargin: 10
                                    topMargin: 9
                                    bottomMargin: 9
                                }

                                spacing: 4

                                // application and time
                                RowLayout {
                                    Layout.fillWidth: true

                                    spacing: 6

                                    Text {
                                        Layout.fillWidth: true

                                        text: historyCard.appName !== ""
                                              ? historyCard.appName
                                              : "Unknown application"

                                        color: Theme.colors.color9

                                        font.family: Theme.fonts.font
                                        font.pixelSize: 10

                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        text: historyCard.time

                                        color: Theme.colors.color9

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
                                    font.pixelSize: 13
                                    font.bold: true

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

                                    elide: Text.ElideRight
                                }
                            }

                            // notification separator
                            Rectangle {
                                anchors {
                                    bottom: parent.bottom
                                    left: parent.left
                                    right: parent.right

                                    leftMargin: 10
                                    rightMargin: 10
                                }

                                height: 1

                                color: Theme.colors.color5

                                visible: historyCard.index
                                         < historyList.count - 1
                            }
                        }
                    }
                }
            }

            // top and left border
            Shape {
                anchors.fill: parent

                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    fillColor: "transparent"

                    strokeColor: Theme.colors.color13
                    strokeWidth: 1

                    startX: centerBackground.width - 0.5
                    startY: 0.5

                    PathLine {
                        x: centerBackground.topLeftRadius
                        y: 0.5
                    }

                    PathCubic {
                        x: 0.5
                        y: centerBackground.topLeftRadius

                        control1X: centerBackground.topLeftRadius * 0.45
                        control1Y: 0.5

                        control2X: 0.5
                        control2Y: centerBackground.topLeftRadius * 0.45
                    }

                    PathLine {
                        x: 0.5
                        y: centerBackground.height - 0.5
                    }
                }
            }
        }
    }
}