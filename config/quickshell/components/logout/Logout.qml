import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../../colors/currentTheme.js" as Theme

PanelWindow {
    id: root

    property bool active: false
    default property list<LogoutButton> buttons

    // panel configuration
    anchors {
        top: true
        left: true
        bottom: true
        right: true
    }

    visible: active
    color: "transparent"

    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    // public functions
    function open(): void {
        active = true
    }

    function close(): void {
        active = false
    }

    function toggle(): void {
        active = !active
    }

    // logout ipc
    IpcHandler {
        target: "logout"

        function open(): void { root.open() }
        function close(): void { root.close() }
        function toggle(): void { root.toggle() }
    }

    // keyboard shortcuts
    Item {
        anchors.fill: parent
        focus: root.active

        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) {
                root.close()
                event.accepted = true
            } else {
                for (let i = 0; i < root.buttons.length; i++) {
                    let button = root.buttons[i]

                    if (event.key === button.keybind) {
                        root.close()
                        button.exec()
                        event.accepted = true
                        break
                    }
                }
            }
        }

        // logout background
        Rectangle {
            color: Theme.colors.color14
            anchors.fill: parent

            // close menu when clicking outside
            MouseArea {
                anchors.fill: parent
                onClicked: root.close()

                // session panel
                Rectangle {
                    id: sessionPanel

                    anchors.centerIn: parent
                    width: Math.min(parent.width * 0.46, 620)
                    height: content.implicitHeight + 40
                    radius: 10
                    color: Theme.colors.color0
                    border.width: 1
                    border.color: Theme.colors.color13

                    // prevent clicks inside the panel from closing it
                    MouseArea {
                        anchors.fill: parent
                        onClicked: mouse.accepted = true
                    }

                    // session panel layout
                    ColumnLayout {
                        id: content

                        anchors.fill: parent
                        anchors.margins: 20
                        spacing: 15

                        // session header
                        ColumnLayout {
                            spacing: 4

                            Text {
                                text: "POWER MENU"
                                font.family: Theme.fonts.font
                                font.pixelSize: 10
                                font.weight: Font.DemiBold
                                font.letterSpacing: 2
                                color: Theme.colors.color8
                            }

                            Text {
                                text: "Choose an action"
                                font.family: Theme.fonts.font
                                font.pixelSize: 22
                                font.weight: Font.Medium
                                color: Theme.colors.color1
                            }
                        }

                        // header divider
                        Rectangle {
                            Layout.fillWidth: true
                            height: 0.5
                            color: Theme.colors.color13
                        }

                        // logout buttons layout
                        GridLayout {
                            Layout.fillWidth: true

                            columns: 2
                            columnSpacing: 10
                            rowSpacing: 10

                            // logout buttons
                            Repeater {
                                model: root.buttons

                                delegate: Rectangle {
                                    id: button

                                    required property LogoutButton modelData

                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 76

                                    radius: 6
                                    color: "transparent"
                                    border.color: Theme.colors.color13
                                    border.width: 1

                                    // button hover background
                                    Rectangle {
                                        anchors.fill: parent
                                        radius: parent.radius
                                        color: Theme.colors.color2
                                        opacity: ma.containsMouse ? 1 : 0

                                        Behavior on opacity {
                                            NumberAnimation {
                                                duration: 160
                                                easing.type: Easing.OutCubic
                                            }
                                        }
                                    }

                                    // button hover border
                                    Rectangle {
                                        anchors.fill: parent
                                        radius: parent.radius
                                        color: "transparent"
                                        border.color: Theme.colors.color6
                                        border.width: 1
                                        opacity: ma.containsMouse ? 1 : 0

                                        Behavior on opacity {
                                            NumberAnimation {
                                                duration: 160
                                                easing.type: Easing.OutCubic
                                            }
                                        }
                                    }

                                    // button interaction
                                    MouseArea {
                                        id: ma

                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor

                                        onClicked: {
                                            root.close()
                                            modelData.exec()
                                        }
                                    }

                                    // button icon and label
                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 18
                                        anchors.rightMargin: 12
                                        spacing: 14

                                        Text {
                                            text: modelData.icon
                                            font.family: Theme.fonts.nerdFont
                                            font.pixelSize: 25
                                            color: Theme.colors.color1
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            text: modelData.text
                                            font.family: Theme.fonts.font
                                            font.pixelSize: 14
                                            font.weight: Font.Medium
                                            color: Theme.colors.color1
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
}
