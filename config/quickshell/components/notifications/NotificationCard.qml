
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts
import "../../colors/currentTheme.js" as Theme

Rectangle {
    id: root

    property var notification

    implicitHeight: 92
    height: 92

    radius: 12

    color: cardMouse.containsMouse
           ? Theme.colors.color2
           : Theme.colors.color0

    border.width: 1
    border.color: Theme.colors.color13

    Behavior on color {
        ColorAnimation {
            duration: 150
        }
    }

    Behavior on border.color {
        ColorAnimation {
            duration: 150
        }
    }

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

        anchors.leftMargin: 12
        anchors.rightMargin: 12
        anchors.topMargin: 8
        anchors.bottomMargin: 8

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

            spacing: 2

            // application name
            Text {
                Layout.fillWidth: true
                Layout.preferredHeight: 14

                text: root.notification
                      ? root.notification.appName || ""
                      : ""

                visible: text !== ""

                textFormat: Text.PlainText
                color: Theme.colors.color8

                font.family: Theme.fonts.font
                font.pixelSize: 10
                font.weight: Font.Medium

                verticalAlignment: Text.AlignVCenter

                maximumLineCount: 1
                wrapMode: Text.NoWrap
                elide: Text.ElideRight
            }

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
                Layout.preferredHeight: 30

                text: root.notification
                      ? root.notification.body || ""
                      : ""

                visible: text !== ""

                textFormat: Text.PlainText
                color: Theme.colors.color12

                font.family: Theme.fonts.font
                font.pixelSize: 12

                verticalAlignment: Text.AlignVCenter

                maximumLineCount: 2
                wrapMode: Text.Wrap
                elide: Text.ElideRight
            }
        }
    }

    // dismiss and hover
    MouseArea {
        id: cardMouse

        anchors.fill: parent

        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            if (root.notification)
                root.notification.dismiss()
        }
    }
}
