//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma UseQApplication

import QtQuick
import Quickshell
import qs.components.bar
import qs.components.border
import qs.components.notifications
import qs.components.logoutMenu
import qs.components.appLauncher

ShellRoot {
    Bar {}
    Notifications {}
    AppLauncher {}

    ScreenBorders {
        left: true
        right: true
        bottom: true
    }

    Logout {
        id: logout

        LogoutButton {
            command: "systemctl poweroff"
            keybind: Qt.Key_P
            text: "Poweroff"
            icon: "󰐥"
        }

        LogoutButton {
            command: "systemctl reboot"
            keybind: Qt.Key_R
            text: "Reboot"
            icon: "󰜉"
        }

        LogoutButton {
            command: "hyprlock"
            keybind: Qt.Key_L
            text: "Lockscreen"
            icon: "󰌾"
        }

        LogoutButton {
            command: "hyprctl dispatch 'hl.dsp.exit()'"
            keybind: Qt.Key_E
            text: "Logout"
            icon: "󰍃"
        }
    }
}