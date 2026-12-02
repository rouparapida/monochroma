import QtQuick
import Quickshell
import Quickshell.Networking
import "../../../colors/currentTheme.js" as Theme

Item {
    id: root
    
    readonly property var devices: Networking.devices.values

    // checks whether any Wi-Fi device is connected
    readonly property bool wifiConnected: {
        return devices.some(device =>
            device.type === DeviceType.Wifi && device.connected
        )
    }

    // checks whether any non-Wi-Fi device is connected
    readonly property bool ethernetConnected: {
        return devices.some(device =>
            device.type !== DeviceType.Wifi && device.connected
        )
    }

    // selects the network icon
    readonly property string wifiIcon: {
        if (ethernetConnected)
            return "󰈀"

        if (wifiConnected)
            return ""

        return ""
    }

    implicitWidth: icon.implicitWidth
    implicitHeight: icon.implicitHeight

    // icon
    Text {
        id: icon

        anchors.centerIn: parent
        text: root.wifiIcon
        color: Theme.colors.color1
        font.family: Theme.fonts.nerdFont
        font.pixelSize: 12
        font.bold: true
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        
        onClicked: {
            Quickshell.execDetached([
                "kitty",
                "-e",
                "nmtui",
            ])
        }
    }
}