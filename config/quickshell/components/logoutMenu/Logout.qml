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

    // layout settings
    readonly property int buttonSize: 88
    readonly property int buttonSpacing: 12
    readonly property int panelPadding: 15

    readonly property int columnCount: Math.max(
        1,
        Math.min(
            buttons.length,
            5,
            Math.floor(
                Math.max(1, width - 64 + buttonSpacing)
                / (buttonSize + buttonSpacing)
            )
        )
    )

    readonly property int rowCount: Math.max(
        1,
        Math.ceil(buttons.length / columnCount)
    )

    // panel configuration
    anchors {
        top: true
        left: true
        bottom: true
        right: true
    }

    visible: active
    color: Theme.colors.color14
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

        // background
        Rectangle {
            anchors.fill: parent
            color: Theme.colors.color14

            MouseArea {
                anchors.fill: parent
                onClicked: root.close()
            }

            // logout panel
            Rectangle {
                id: sessionPanel

                anchors.centerIn: parent

                width: root.columnCount * root.buttonSize
                    + (root.columnCount - 1) * root.buttonSpacing
                    + root.panelPadding * 2

                height: root.rowCount * root.buttonSize
                    + (root.rowCount - 1) * root.buttonSpacing
                    + root.panelPadding * 2

                radius: 16
                color: Theme.colors.color0
                
                border.width: 1
                border.color: Theme.colors.color13

                // prevent outside click
                MouseArea {
                    anchors.fill: parent
                    onClicked: mouse.accepted = true
                }

                // button grid
                GridLayout {
                    anchors.fill: parent
                    anchors.margins: root.panelPadding

                    columns: root.columnCount
                    columnSpacing: root.buttonSpacing
                    rowSpacing: root.buttonSpacing

                    Repeater {
                        model: root.buttons

                        delegate: Rectangle {
                            id: buttonDelegate

                            required property LogoutButton modelData

                            Layout.preferredWidth: root.buttonSize
                            Layout.preferredHeight: root.buttonSize

                            radius: 10

                            color: ma.containsMouse
                                ? Theme.colors.color3
                                : Theme.colors.color2

                            Behavior on color {
                                ColorAnimation {
                                    duration: 150
                                    easing.type: Easing.OutCubic
                                }
                            }

                            Behavior on border.color {
                                ColorAnimation {
                                    duration: 150
                                    easing.type: Easing.OutCubic
                                }
                            }

                            Behavior on scale {
                                NumberAnimation {
                                    duration: 150
                                    easing.type: Easing.OutCubic
                                }
                            }

                            // emoji
                            Text {
                                anchors.centerIn: parent

                                text: buttonDelegate.modelData.icon
                                font.pixelSize: 42

                                color: Theme.colors.color1
                            }

                            // interaction
                            MouseArea {
                                id: ma

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor

                                onClicked: {
                                    root.close()
                                    buttonDelegate.modelData.exec()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}