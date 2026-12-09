
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts
import "../../colors/currentTheme.js" as Theme

Rectangle {
    id: root

    property var notification

    implicitHeight: 85
    height: 85

    radius: 12
    color: Theme.colors.color0
    border.width: 1
    border.color: Theme.colors.color13

    // notification timeout
    function updateTimeout() {
        timeout.stop()

        if (root.notification
                && root.notification.urgency !== NotificationUrgency.Critical) {
            timeout.start()
        }
    }

    onNotificationChanged: updateTimeout()
    Component.onCompleted: updateTimeout()

    Timer {
        id: timeout

        interval: 5000
        repeat: false

        onTriggered: {
            if (root.notification)
                root.notification.dismiss()
        }
    }

    // card content
    RowLayout {
        anchors.fill: parent

        anchors.leftMargin: 14
        anchors.rightMargin: 14
        anchors.topMargin: 10
        anchors.bottomMargin: 10

        spacing: 10

        // notification image
        Image {
            Layout.preferredWidth: 40
            Layout.preferredHeight: 40

            Layout.alignment: Qt.AlignVCenter

            fillMode: Image.PreserveAspectFit
            asynchronous: true

            source: root.notification
                    ? root.notification.image
                      || root.notification.appIcon
                      || ""
                    : ""

            visible: source.toString() !== ""
        }

        // notification information
        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter

            spacing: 3

            // summary
            Text {
                Layout.fillWidth: true
                Layout.preferredHeight: 18

                text: root.notification
                      ? root.notification.summary || ""
                      : ""

                textFormat: Text.PlainText
                color: Theme.colors.color1

                font.family: Theme.fonts.font
                font.pixelSize: 14
                font.weight: Font.DemiBold

                verticalAlignment: Text.AlignVCenter
                maximumLineCount: 1
                wrapMode: Text.NoWrap
                elide: Text.ElideRight
            }

            // body
            Text {
                Layout.fillWidth: true
                Layout.preferredHeight: 32

                text: root.notification
                      ? root.notification.body || ""
                      : ""

                visible: text !== ""

                textFormat: Text.PlainText
                color: Theme.colors.color12

                font.family: Theme.fonts.font
                font.pixelSize: 13

                verticalAlignment: Text.AlignVCenter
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
