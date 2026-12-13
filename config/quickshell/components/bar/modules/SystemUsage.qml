
import QtQuick
import Quickshell
import Quickshell.Io
import "../../../colors/currentTheme.js" as Theme

Rectangle {
    id: root

    color: "transparent"

    implicitWidth: content.implicitWidth
    implicitHeight: content.implicitHeight

    width: implicitWidth
    height: implicitHeight

    property int cpuUsage: -1
    property int ramUsage: -1

    property real previousCpuTotal: -1
    property real previousCpuIdle: -1

    // update cpu and ram values
    function updateStats(output) {
        if (!output || !output.trim())
            return

        const values = output.trim().split(/\s+/).map(Number)

        if (values.length < 4 || !values.every(Number.isFinite))
            return

        const [cpuTotal, cpuIdle, memTotal, memAvailable] = values

        // calculate cpu usage
        if (previousCpuTotal >= 0) {
            const totalDelta = cpuTotal - previousCpuTotal
            const idleDelta = cpuIdle - previousCpuIdle

            if (totalDelta > 0) {
                cpuUsage = Math.max(0, Math.min(100,
                    Math.round((1 - idleDelta / totalDelta) * 100)
                ))
            }
        }

        previousCpuTotal = cpuTotal
        previousCpuIdle = cpuIdle

        // calculate ram usage
        if (memTotal > 0) {
            ramUsage = Math.max(0, Math.min(100,
                Math.round((memTotal - memAvailable) / memTotal * 100)
            ))
        }
    }

    Row {
        id: content

        anchors.centerIn: parent

        width: implicitWidth
        height: implicitHeight

        spacing: 10

        // cpu
        Row {
            spacing: 4
            height: implicitHeight

            Text {
                anchors.verticalCenter: parent.verticalCenter

                text: ""

                color: Theme.colors.color1
                font.family: Theme.fonts.nerdFont
                font.pixelSize: 12
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter

                text: root.cpuUsage >= 0
                    ? root.cpuUsage + "%"
                    : "--%"

                color: Theme.colors.color1
                font.family: Theme.fonts.font
                font.pixelSize: 11
                font.weight: Font.Medium
            }
        }

        // ram
        Row {
            spacing: 4
            height: implicitHeight

            Text {
                anchors.verticalCenter: parent.verticalCenter

                text: ""

                color: Theme.colors.color1
                font.family: Theme.fonts.nerdFont
                font.pixelSize: 12
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter

                text: root.ramUsage >= 0
                    ? root.ramUsage + "%"
                    : "--%"

                color: Theme.colors.color1
                font.family: Theme.fonts.font
                font.pixelSize: 11
                font.weight: Font.Medium
            }
        }
    }

    // collect system statistics
    Process {
        id: statsProcess

        command: [
            "awk",
            "/^cpu / { for (i = 2; i <= 9; i++) total += $i; idle = $5 + $6 } /^MemTotal:/ { memTotal = $2 } /^MemAvailable:/ { memAvailable = $2 } END { printf \"%.0f %.0f %.0f %.0f\\n\", total, idle, memTotal, memAvailable }",
            "/proc/stat",
            "/proc/meminfo"
        ]

        running: true

        stdout: StdioCollector {
            onStreamFinished: root.updateStats(this.text)
        }
    }

    // refresh every second
    Timer {
        interval: 1000
        running: true
        repeat: true

        onTriggered: {
            if (!statsProcess.running)
                statsProcess.running = true
        }
    }

    // invisible clickable area
    MouseArea {
        anchors.fill: parent
        z: 10

        cursorShape: Qt.PointingHandCursor

        onClicked: {
            Quickshell.execDetached([
                "kitty",
                "-e",
                "btop",
            ])
        }
    }
}
