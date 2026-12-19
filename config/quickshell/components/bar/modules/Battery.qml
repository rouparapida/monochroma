import QtQuick
import Quickshell.Services.UPower
import "../../../colors/currentTheme.js" as Theme

Row {
    id: root

    // main battery device and charging state
    readonly property var battery: UPower.displayDevice
    readonly property bool pluggedIn: !UPower.onBattery

    // returns the battery percentage as an int
    readonly property int batteryPercentage: {
        if (!battery || !battery.ready)
            return -1

        const raw = Number(battery.percentage)

        if (!Number.isFinite(raw))
            return -1

        // normalize values between 0 and 1 into percentages
        return Math.round(raw <= 1 ? raw * 100 : raw)
    }

    spacing: 2

    // icon
    Text {
        anchors.verticalCenter: parent.verticalCenter

        text: {
            if (root.pluggedIn)
                return ""
            if (root.batteryPercentage < 0)
                return ""
            if (root.batteryPercentage >= 90)
                return ""
            if (root.batteryPercentage >= 70)
                return ""
            if (root.batteryPercentage >= 40)
                return ""
            if (root.batteryPercentage >= 15)
                return ""

            return ""
        }

        color: Theme.colors.color1
        font.family: Theme.fonts.nerdFont
        font.pixelSize: 12
    }

    // percentage label
    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: root.batteryPercentage >= 0 ? root.batteryPercentage + "%" : "--%"
        color: Theme.colors.color1
        font.family: Theme.fonts.font
        font.pixelSize: 11
        font.weight: Font.Medium
    }

    // mouse area para ativar o profile selector
}