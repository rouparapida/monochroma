
import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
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
            topLeftRadius: 10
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

                    Text {
                        Layout.fillWidth: true

                        text: "Notifications"
                        color: Theme.colors.color1
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Text {
                        text: "Clear all"
                        color: Theme.colors.color11

                        visible: root.historyModel && root.historyModel.count > 0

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

                    // empty history
                    Text {
                        anchors.centerIn: parent

                        visible: !root.historyModel || root.historyModel.count === 0

                        text: "No notifications yet"
                        color: Theme.colors.color10
                        font.pixelSize: 12
                    }

                    // notification history
                    ListView {
                        id: historyList

                        anchors.fill: parent
                        visible: root.historyModel && root.historyModel.count > 0
                        clip: true
                        spacing: 8
                        model: root.historyModel

                        boundsBehavior: Flickable.StopAtBounds

                        delegate: Rectangle {
                            id: historyCard

                            required property string summary
                            required property string body
                            required property string appName
                            required property string time

                            width: historyList.width
                            height: 82

                            radius: 8
                            color: Theme.colors.color0

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 10

                                spacing: 3

                                // application and time
                                RowLayout {
                                    Layout.fillWidth: true

                                    Text {
                                        Layout.fillWidth: true

                                        text: historyCard.appName !== ""
                                              ? historyCard.appName
                                              : "Unknown application"

                                        color: Theme.colors.color12
                                        font.pixelSize: 10
                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        text: historyCard.time
                                        color: Theme.colors.color12
                                        font.pixelSize: 10
                                    }
                                }

                                // notification summary
                                Text {
                                    Layout.fillWidth: true

                                    text: historyCard.summary
                                    color: Theme.colors.color12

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
                                    font.pixelSize: 11

                                    elide: Text.ElideRight
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
