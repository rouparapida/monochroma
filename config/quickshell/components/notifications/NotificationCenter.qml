import Quickshell
import QtQuick
import QtQuick.Layouts
import "../../colors/currentTheme.js" as Theme

PanelWindow {
    id: root

    property var historyModel

    signal closeRequested()

    anchors {bottom: true; right: true}
    margins {bottom: 10; right: 10}
    implicitWidth: 400
    implicitHeight: Math.min(centerColumn.implicitHeight + 24, 520)
    color: "transparent"

    // center background
    Rectangle {
        anchors.fill: parent
        radius: 10
        color: Theme.colors.color0
        border.width: 1
        border.color: Theme.colors.color13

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

            // empty history
            Text {
                Layout.fillWidth: true
                visible: !root.historyModel || root.historyModel.count === 0
                text: "No notifications yet"
                color: Theme.colors.color10
                horizontalAlignment: Text.AlignHCenter
            }

            // notification history
            ListView {
                id: historyList

                Layout.fillWidth: true
                Layout.preferredHeight: root.historyModel && root.historyModel.count > 0 ? Math.min(contentHeight, 420) : 0
                visible: root.historyModel && root.historyModel.count > 0
                clip: true
                spacing: 8
                model: root.historyModel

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