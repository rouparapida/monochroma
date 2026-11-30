import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts
import "../../colors/currentTheme.js" as Theme

Rectangle {
    id: root

    property var notification

    Layout.fillWidth: true
    height: 85
    radius: 12

    color: Theme.colors.color0
    border.width: 1
    border.color: Theme.colors.color13

    // notification timeout
    Timer {
        running: root.notification
                 && root.notification.urgency !== NotificationUrgency.Critical

        interval: 5000

        onTriggered: root.notification.dismiss()
    }

    // card content
    RowLayout {
        anchors.fill: parent
        anchors.margins: 15
        spacing: 10

        // app icon
        Image {
            Layout.preferredHeight: 40
            Layout.preferredWidth: 40
            Layout.alignment: Qt.AlignCenter

            fillMode: Image.PreserveAspectFit

            source: root.notification
                    ? root.notification.image
                      || root.notification.appIcon
                      || ""
                    : ""

            visible: source.toString() !== ""
        }

        // notification info
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.alignment: Qt.AlignVCenter

            spacing: 5

            // app name and indicator
            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Rectangle {
                    Layout.preferredWidth: 5
                    Layout.preferredHeight: 5

                    radius: 3
                    color: Theme.colors.color10

                    Layout.alignment: Qt.AlignVCenter
                }

                Text {
                    Layout.fillWidth: true

                    text: root.notification
                            ? root.notification.appName
                              || "Unknown application"
                            : "Unknown application"

                    color: Theme.colors.color9

                    font.family: Theme.fonts.font
                    font.pixelSize: 12
                    font.weight: Font.Medium

                    elide: Text.ElideRight
                }
            }

            // notification summary
            Text {
                Layout.fillWidth: true

                text: root.notification
                        ? root.notification.summary
                        : ""

                color: Theme.colors.color1

                font.family: Theme.fonts.font
                font.pixelSize: 13
                font.weight: Font.DemiBold

                maximumLineCount: 2
                wrapMode: Text.Wrap
                elide: Text.ElideRight
            }

            // notification body
            Text {
                Layout.fillWidth: true

                text: root.notification
                        ? root.notification.body
                        : ""

                visible: text !== ""

                color: Theme.colors.color12

                font.family: Theme.fonts.font
                font.pixelSize: 12

                maximumLineCount: 2
                wrapMode: Text.Wrap
                elide: Text.ElideRight
            }
        }
    }

    // dismiss notification
    MouseArea {
        anchors.fill: parent

        cursorShape: Qt.PointingHandCursor

        onClicked: {
            if (root.notification)
                root.notification.dismiss()
        }
    }
}