import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts
import "../../colors/currentTheme.js" as Theme

Rectangle {
    id: root

    property var notification

    Layout.fillWidth: true
    Layout.preferredHeight: 80
    radius: 12
    color: Theme.colors.color0
    border.width: 1
    border.color: Theme.colors.color13

    // notification timeout
    Timer {
        running: root.notification && root.notification.urgency !== NotificationUrgency.Critical
        interval: 5000
        onTriggered: root.notification.dismiss()
    }

    // card content
    RowLayout {
        anchors.fill: parent
        anchors.margins: 10

        spacing: 10

        // application icon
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

        // notification text
        ColumnLayout {
            Layout.fillWidth: true

            spacing: 2

            Text {
                Layout.fillWidth: true
                text: root.notification
                      ? root.notification.summary
                      : ""
                font.pixelSize: 14
                font.bold: true
                color: Theme.colors.color1
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                text: root.notification
                      ? root.notification.body
                      : ""
                visible: text !== ""
                font.pixelSize: 12
                color: Theme.colors.color12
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