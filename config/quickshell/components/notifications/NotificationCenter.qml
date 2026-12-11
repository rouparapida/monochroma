
import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../../colors/currentTheme.js" as Theme

PanelWindow {
    id: root

    property var historyModel

    signal closeRequested()

    // panel settings
    property int panelWidth: 390
    property int panelMaxHeight: 900
    property int panelMargin: 16
    property int rightMargin: 10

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
    WlrLayershell.layer: WlrLayer.Overlay

    // background
    Item {
        anchors.fill: parent

        MouseArea {
            anchors.fill: parent
            onClicked: root.closeRequested()
        }

        // notification center
        Rectangle {
            id: panel

            anchors {
                top: parent.top
                right: parent.right
            
                topMargin: 10
                rightMargin: root.rightMargin
            }

            width: root.panelWidth
            height: Math.max(
                1,
                Math.min(
                    root.panelMaxHeight,
                    parent.height - root.panelMargin * 2
                )
            )

            radius: 16

            color: Theme.colors.color0

            border.width: 1
            border.color: Theme.colors.color13

            // keep clicks inside the panel
            MouseArea {
                anchors.fill: parent
                onClicked: mouse.accepted = true
            }

            // main content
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

                    Rectangle {
                        Layout.preferredWidth: 42
                        Layout.preferredHeight: 42

                        radius: 12
                        color: Theme.colors.color2

                        Text {
                            anchors.centerIn: parent

                            text: "󰂚"
                            color: Theme.colors.color11

                            font.family: Theme.fonts.nerdFont
                            font.pixelSize: 22
                        }
                    }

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

                // section header
                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: "RECENT"

                        color: Theme.colors.color9

                        font.family: Theme.fonts.font
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    // clear history
                    Rectangle {
                        id: clearButton

                        visible: root.historyModel
                                 && root.historyModel.count > 0

                        width: 72
                        height: 26
                        radius: height / 2

                        color: clearMouse.containsMouse
                               ? Theme.colors.color4
                               : Theme.colors.color2

                        Behavior on color {
                            ColorAnimation {
                                duration: 140
                            }
                        }

                        Text {
                            anchors.centerIn: parent

                            text: "Clear all"

                            color: Theme.colors.color10

                            font.family: Theme.fonts.font
                            font.pixelSize: 11
                            font.weight: Font.Medium
                        }

                        MouseArea {
                            id: clearMouse

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                if (root.historyModel)
                                    root.historyModel.clear()
                            }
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

                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter

                            width: 64
                            height: 64

                            radius: 16
                            color: Theme.colors.color2

                            Text {
                                anchors.centerIn: parent

                                text: "󰂜"
                                color: Theme.colors.color8

                                font.family: Theme.fonts.nerdFont
                                font.pixelSize: 30
                            }
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter

                            text: "You're all caught up"

                            color: Theme.colors.color11

                            font.family: Theme.fonts.font
                            font.pixelSize: 15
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

                            width: historyList.width

                            implicitHeight: cardContent.implicitHeight + 20
                            height: implicitHeight

                            radius: 10
                            color: Theme.colors.color2

                            // card content
                            ColumnLayout {
                                id: cardContent

                                anchors {
                                    top: parent.top
                                    left: parent.left
                                    right: parent.right

                                    topMargin: 10
                                    leftMargin: 12
                                    rightMargin: 12
                                }

                                spacing: 6

                                // application and time
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 6

                                    Rectangle {
                                        Layout.preferredWidth: 5
                                        Layout.preferredHeight: 5
                                        Layout.alignment: Qt.AlignVCenter

                                        radius: 3
                                        color: Theme.colors.color10
                                    }

                                    Text {
                                        Layout.fillWidth: true

                                        text: historyCard.appName !== ""
                                              ? historyCard.appName
                                              : "Unknown application"

                                        color: Theme.colors.color9

                                        font.family: Theme.fonts.font
                                        font.pixelSize: 11
                                        font.weight: Font.Medium

                                        maximumLineCount: 1
                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        text: historyCard.time

                                        color: Theme.colors.color8

                                        font.family: Theme.fonts.font
                                        font.pixelSize: 11
                                    }
                                }

                                // notification summary
                                Text {
                                    Layout.fillWidth: true

                                    text: historyCard.summary

                                    textFormat: Text.PlainText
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

                                    textFormat: Text.PlainText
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
                                    acceptedButtons: Qt.NoButton
                                    hoverEnabled: true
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
        }
    }
}
