import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs.components.appLauncher.modules
import "../../colors/currentTheme.js" as Theme
import "logic/AppSearch.js" as AppSearch

PanelWindow {
    id: root

    property int maxVisibleResults: 6
    property int maxResults: 80
    property int resultRowHeight: 36
    property int launcherWidth: 680
    property int cardRadius: 16
    property int panelBottomMargin: 0

    property var searchEntries: []
    property var extraEntries: []
    property var allResults: []
    property var results: []

    property int selectedIndex: 0

    property real visualOffset: 0
    property real visualOpacity: 1
    property bool closing: false

    readonly property int visibleResultCount:
        Math.min(results.length, Math.max(0, maxVisibleResults))

    readonly property int resultsViewportHeight:
        visibleResultCount > 0
        ? visibleResultCount * resultRowHeight
          + (visibleResultCount - 1) * resultsView.spacing
        : 0

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"
    visible: false

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    exclusionMode: ExclusionMode.Ignore

    // opening animation
    ParallelAnimation {
        id: openAnimation

        NumberAnimation {
            target: root
            property: "visualOffset"
            to: 0
            duration: 300
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            target: root
            property: "visualOpacity"
            to: 1
            duration: 200
            easing.type: Easing.OutCubic
        }
    }

    // closing animation
    NumberAnimation {
        id: closeAnimation

        target: root
        property: "visualOpacity"
        to: 0
        duration: 180
        easing.type: Easing.InCubic

        onStopped: {
            if (root.closing) {
                root.visible = false
                root.closing = false
            }
        }
    }

    // build and cache the application catalog
    function rebuildSearchEntries(): void {
        let entries = DesktopEntries.applications.values.concat(extraEntries)

        entries.sort(function(a, b) {
            const nameA = String(
                (a && (a.name || a.id)) || ""
            ).toLowerCase()

            const nameB = String(
                (b && (b.name || b.id)) || ""
            ).toLowerCase()

            if (nameA < nameB)
                return -1

            if (nameA > nameB)
                return 1

            return 0
        })

        searchEntries = entries

        allResults = entries.map(function(entry) {
            return { entry: entry }
        })

        refreshResults()
    }

    // refresh the displayed results
    function refreshResults(): void {
        searchTimer.stop()

        const query = searchField.text.trim()

        if (query.length === 0) {
            results = allResults
        } else {
            results = AppSearch.search(
                searchEntries,
                query,
                maxResults
            )
        }

        selectedIndex = 0

        Qt.callLater(function() {
            if (root.results.length > 0)
                resultsView.positionViewAtBeginning()
        })
    }

    // schedule search
    function scheduleResultsRefresh(): void {
        searchTimer.restart()
    }

    // search debounce
    Timer {
        id: searchTimer
        interval: 50
        repeat: false

        onTriggered: root.refreshResults()
    }

    // load application catalog on startup
    Component.onCompleted: {
        rebuildSearchEntries()
    }

    // update catalog when applications change
    Connections {
        target: DesktopEntries

        function onApplicationsChanged(): void {
            root.rebuildSearchEntries()
        }
    }

    // update catalog when custom entries change
    onExtraEntriesChanged: {
        rebuildSearchEntries()
    }

    // open launcher
    function open(): void {
        searchTimer.stop()

        searchField.text = ""
        refreshResults()

        closing = false
        closeAnimation.stop()
        openAnimation.stop()

        if (!visible) {
            visualOffset = launcherCard.height + panelBottomMargin + 24
            visualOpacity = 0
        }

        visible = true

        openAnimation.start()

        Qt.callLater(function() {
            searchField.focusInput()
        })
    }

    // close launcher
    function close(): void {
        if (!visible || closing)
            return

        searchTimer.stop()

        openAnimation.stop()

        closing = true
        closeAnimation.start()
    }

    // toggle launcher
    function toggle(): void {
        if (visible && !closing)
            close()
        else
            open()
    }

    // launcher ipc
    IpcHandler {
        target: "appLauncher"

        function toggle(): void { root.toggle() }
        function open(): void { root.open() }
        function close(): void { root.close() }
    }

    // navigate results
    function moveSelection(direction: int): void {
        if (results.length === 0)
            return

        selectedIndex =
            (selectedIndex + direction + results.length) % results.length

        Qt.callLater(function() {
            resultsView.positionViewAtIndex(
                root.selectedIndex,
                ListView.Contain
            )
        })
    }

    // launch selected application
    function launchSelected(): void {
        if (selectedIndex < 0 || selectedIndex >= results.length)
            return

        const entry = results[selectedIndex].entry

        if (!entry)
            return

        if (typeof entry.execute === "function") {
            entry.execute()
        } else if (entry.command && entry.command.length > 0) {
            Quickshell.execDetached({
                command: entry.command,
                workingDirectory: entry.workingDirectory || undefined
            })
        } else {
            return
        }

        close()
    }

    // keyboard shortcuts
    function handleKey(event): void {
        switch (event.key) {
        case Qt.Key_Down:
            moveSelection(1)
            event.accepted = true
            break

        case Qt.Key_Up:
            moveSelection(-1)
            event.accepted = true
            break

        case Qt.Key_Return:
        case Qt.Key_Enter:
            launchSelected()
            event.accepted = true
            break

        case Qt.Key_Escape:
            close()
            event.accepted = true
            break
        }
    }

    // background overlay
    Rectangle {
        id: backdrop

        anchors.fill: parent
        color: "transparent"

        MouseArea {
            anchors.fill: parent
            onClicked: root.close()
        }
    }

    // launcher container
    Item {
        id: launcherContainer

        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: parent.bottom
            bottomMargin: root.panelBottomMargin
        }

        width: Math.min(root.launcherWidth, parent.width - 48)
        height: launcherCard.height

        opacity: root.visualOpacity

        transform: Translate {
            y: root.visualOffset
        }

        // animate width changes
        Behavior on width {
            NumberAnimation {
                duration: 220
                easing.type: Easing.OutCubic
            }
        }

        // launcher panel
        Rectangle {
            id: launcherCard

            width: parent.width
            height: contentColumn.implicitHeight + 28

            radius: 0
            topRightRadius: cardRadius
            topLeftRadius: cardRadius
            color: Theme.colors.color0

            clip: true

            // animate height changes
            Behavior on height {
                NumberAnimation {
                    duration: 220
                    easing.type: Easing.OutCubic
                }
            }

            // keep clicks inside the panel
            MouseArea {
                anchors.fill: parent
                onClicked: mouse.accepted = true
            }

            // content
            Column {
                id: contentColumn

                anchors {
                    fill: parent
                    margins: 14
                }

                spacing: 10

                // application list
                Column {
                    id: resultsSection

                    width: parent.width

                    visible: root.results.length > 0
                             || searchField.text.trim().length > 0

                    spacing: 6

                    // application results
                    ListView {
                        id: resultsView

                        width: parent.width
                        height: root.resultsViewportHeight

                        visible: root.results.length > 0

                        clip: true
                        spacing: 2

                        model: root.results
                        currentIndex: root.selectedIndex

                        boundsBehavior: Flickable.StopAtBounds
                        reuseItems: true
                        cacheBuffer: root.resultRowHeight * 2

                        delegate: ResultRow {
                            required property var modelData
                            required property int index

                            width: resultsView.width
                            height: root.resultRowHeight

                            entry: modelData.entry
                            selected: index === root.selectedIndex

                            foregroundColor: Theme.colors.color1
                            selectionColor: Theme.colors.color1

                            fontFamily: Theme.fonts.font
                            iconFontFamily: Theme.fonts.nerdFont

                            onHovered: {
                                root.selectedIndex = index
                            }

                            onActivated: {
                                root.selectedIndex = index
                                root.launchSelected()
                            }
                        }
                    }

                    // empty search state
                    Item {
                        width: parent.width
                        height: 42

                        visible: root.results.length === 0
                                 && searchField.text.trim().length > 0

                        Column {
                            anchors.centerIn: parent
                            spacing: 3

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter

                                text: "No applications found"
                                color: Theme.colors.color1

                                font.family: Theme.fonts.font
                                font.pixelSize: 12
                                font.weight: Font.Medium
                            }
                        }
                    }
                }

                // search field
                SearchField {
                    id: searchField

                    width: parent.width
                    height: 36

                    onTextChanged: root.scheduleResultsRefresh()

                    onKeyPressed: function(event) {
                        root.handleKey(event)
                    }
                }
            }
        }
    }
}
