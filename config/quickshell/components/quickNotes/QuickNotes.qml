
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../../colors/currentTheme.js" as Theme

PanelWindow {
    id: root

    // panel settings
    property int panelWidth: 600
    property int panelHeight: 300
    property int panelTopMargin: 10

    // note state
    property string noteText: ""
    property string currentFilePath: ""

    visible: false
    color: "transparent"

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

    WlrLayershell.layer: WlrLayer.Overlay

    WlrLayershell.keyboardFocus: root.visible
        ? WlrKeyboardFocus.Exclusive
        : WlrKeyboardFocus.None

    // restore editor focus when opening
    onVisibleChanged: {
        if (visible) {
            Qt.callLater(function() {
                noteEditor.forceActiveFocus()
            })
        }
    }

    // ipc
    IpcHandler {
        target: "notes"

        function toggle(): void {
            root.visible = !root.visible
        }

        function open(): void {
            root.visible = true
        }

        function close(): void {
            root.visible = false
        }
    }

    // background
    Item {
        anchors.fill: parent

        // close when clicking outside the panel
        MouseArea {
            anchors.fill: parent

            onClicked: root.visible = false
        }

        // notes panel
        Rectangle {
            id: panel

            anchors {
                top: parent.top
                horizontalCenter: parent.horizontalCenter
                topMargin: root.panelTopMargin
            }

            width: Math.max(
                1,
                Math.min(root.panelWidth, parent.width - 32)
            )

            height: Math.max(
                1,
                Math.min(
                    root.panelHeight,
                    parent.height - root.panelTopMargin - 24
                )
            )

            radius: 16

            color: Theme.colors.color0

            border.width: 1
            border.color: Theme.colors.color13

            // keep clicks inside the panel
            MouseArea {
                anchors.fill: parent
                onClicked: mouse.accepted = true
            }

            // main content
            ColumnLayout {
                anchors {
                    fill: parent
                    margins: 18
                }

                spacing: 14

                // header
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        Text {
                            text: "Notes"

                            color: Theme.colors.color1

                            font.family: Theme.fonts.font
                            font.pixelSize: 17
                            font.weight: Font.DemiBold
                        }

                        Text {
                            text: "Quick notes · current session"

                            color: Theme.colors.color9

                            font.family: Theme.fonts.font
                            font.pixelSize: 12
                        }
                    }
                }

                // editor area
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    radius: 12

                    color: "transparent"

                    ScrollView {
                        id: editorScroll

                        anchors {
                            fill: parent
                            margins: 5
                        }

                        clip: true

                        ScrollBar.vertical.policy: ScrollBar.AsNeeded

                        TextArea {
                            id: noteEditor

                            width: editorScroll.availableWidth

                            text: root.noteText

                            onTextChanged: {
                                if (root.noteText !== text)
                                    root.noteText = text
                            }

                            placeholderText: "Start writing..."

                            placeholderTextColor: Theme.colors.color8

                            color: Theme.colors.color11

                            selectionColor: Theme.colors.color5
                            selectedTextColor: Theme.colors.color1

                            font.family: Theme.fonts.font
                            font.pixelSize: 16

                            wrapMode: TextEdit.Wrap

                            selectByMouse: true

                            textFormat: TextEdit.PlainText

                            background: null
                            padding: 0
                        }
                    }
                }
            }
        }
    }
}
