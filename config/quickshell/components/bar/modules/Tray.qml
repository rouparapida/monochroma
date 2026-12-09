import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick
import "../../../colors/currentTheme.js" as Theme

Item {
    id: root

    property var panelWindow

    readonly property bool hasTrayItems: SystemTray.items.values.length > 0

    implicitWidth: contentRow.implicitWidth
    implicitHeight: 26

    Row {
        id: contentRow

        anchors.verticalCenter: parent.verticalCenter
        spacing: 6

        Repeater {
            model: SystemTray.items

            delegate: IconImage {
                id: trayIcon

                required property SystemTrayItem modelData

                source: modelData.icon
                implicitSize: 16

                anchors.verticalCenter: parent ? parent.verticalCenter : undefined

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor

                    onClicked: mouse => {
                        if (mouse.button === Qt.LeftButton) {
                            modelData.activate()
                        } else if (mouse.button === Qt.RightButton) {
                            if (!modelData.hasMenu || !root.panelWindow) {
                                console.log("No menu or panel window available")
                                return
                            }

                            const pos = trayIcon.mapToItem(
                                null,
                                trayIcon.width / 2,
                                trayIcon.height
                            )

                            modelData.display(
                                root.panelWindow,
                                pos.x,
                                pos.y
                            )
                        }
                    }
                }
            }
        }

        Text {
            visible: !root.hasTrayItems

            anchors.verticalCenter: parent.verticalCenter

            text: "No trays found"
            color: Theme.colors.color7
            font.pixelSize: 11
            font.weight: Font.Medium
            font.family: Theme.fonts.font
        }
    }
}