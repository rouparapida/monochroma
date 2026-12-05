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

    property real panelOffsetX: 0
    property bool closing: false
    property bool initialized: false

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

    // opening animation
    ParallelAnimation {
        id: openAnimation

        NumberAnimation {
            target: root
            property: "panelOffsetX"
            to: 0
            duration: 280
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            target: centerBackground
            property: "opacity"
            to: 1
            duration: 200
            easing.type: Easing.OutCubic
        }
    }

    // closing animation 
    NumberAnimation {
        id: closeAnimation

        target: centerBackground
        property: "opacity"
        to: 0
        duration: 180
        easing.type: Easing.InCubic

        onStopped: {
            if (root.closing) {
                root.closing = false
                root.closeRequested()
            }
        }
    }

    // open panel
    function openPanel(): void {
        closing = false

        closeAnimation.stop()
        openAnimation.stop()

        panelOffsetX = centerBackground.width + 24
        centerBackground.opacity = 0

        openAnimation.start()
    }

    // close panel
    function requestClose(): void {
        if (!visible || closing)
            return

        openAnimation.stop()

        closing = true
        closeAnimation.start()
    }

    // handle visibility changes
    onVisibleChanged: {
        if (initialized && visible)
            openPanel()
    }

    Component.onCompleted: {
        initialized = true

        if (visible)
            openPanel()
    }

    // outside click detection
    Item {
        anchors.fill: parent

        MouseArea {
            anchors.fill: parent
            onClicked: root.requestClose()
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
            height: Math.min(parent.height - 32, 800)

            radius: 0
            topLeftRadius: 16
            bottomLeftRadius: 16

            color: Theme.colors.color0

            // slide animation
            transform: Translate {
                x: root.panelOffsetX
            }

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
                            font.pixelSize: 22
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
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Text {
                        visible: root.historyModel
                                 && root.historyModel.count > 0

                        text: "Clear all"

                        color: Theme.colors.color10
                        font.family: Theme.fonts.font
                        font.pixelSize: 12
                        font.weight: Font.Medium

                        MouseArea {
                            anchors.fill: parent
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

                        // empty icon
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 64
                            height: 64
                            radius: 16
                            color: Theme.colors.color3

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
                            font.pixelSize: 16
                            font.weight: Font.Medium
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "New notifications will appear here"
                            color: Theme.colors.color9
                            font.family: Theme.fonts.font
                            font.pixelSize: 12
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
                            radius: 10
                            color: Theme.colors.color2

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
                                        font.pixelSize: 11
                                        font.weight: Font.Medium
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
                                    acceptedButtons: Qt.NoButton
                                    cursorShape: Qt.PointingHandCursor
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
