
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Notifications
import QtQuick

Scope {
    id: root

    property bool centerOpen: false

    // notification history
    ListModel {
        id: history
    }

    // notification server
    NotificationServer {
        id: server

        actionsSupported: true
        bodySupported: true
        imageSupported: true

        onNotification: n => {
            n.tracked = true

            history.insert(0, {
                summary: n.summary || "",
                body: n.body || "",
                appName: n.appName || "",
                time: Qt.formatDateTime(new Date(), "HH:mm")
            })

            if (history.count > 50)
                history.remove(50, history.count - 50)
        }
    }

    // notification center ipc
    IpcHandler {
        target: "notificationCenter"

        function toggle(): void {
            root.centerOpen = !root.centerOpen
        }

        function open(): void {
            root.centerOpen = true
        }

        function close(): void {
            root.centerOpen = false
        }
    }

    // popup notifications
    PanelWindow {
        id: popupWindow

        visible: !root.centerOpen

        anchors {
            bottom: true
            right: true
        }

        margins {
            bottom: 10
            right: 10
        }

        implicitWidth: 380
        implicitHeight: popupColumn.implicitHeight

        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay

        Column {
            id: popupColumn

            width: parent.width
            spacing: 8

            Repeater {
                model: server.trackedNotifications

                delegate: NotificationCard {
                    required property var modelData

                    width: popupColumn.width
                    notification: modelData
                }
            }
        }
    }

    // notification center
    NotificationCenter {
        visible: root.centerOpen

        historyModel: history

        onCloseRequested: {
            root.centerOpen = false
        }
    }
}
