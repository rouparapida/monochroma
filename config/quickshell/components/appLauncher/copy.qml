
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs.components.appLauncher.modules
import "../../colors/currentTheme.js" as Theme
import "logic/AppSearch.js" as AppSearch

PanelWindow {
    id: root

    // public configuration
    property int maxVisibleResults: 6
    property int maxResults: 80
    property int resultRowHeight: 36
    property int launcherWidth: 560
    property int cardRadius: 16
    property int panelBottomMargin: 0
    property var extraEntries: []

    // application catalog
    property var searchEntries: []
    property var allResults: []

    // launcher state
    property var results: []
    property int selectedIndex: 0
    property bool closing: false

    // calculate visible results height
    readonly property int visibleResultCount:
        Math.min(results.length, Math.max(0, maxVisibleResults))

    readonly property int resultsViewportHeight:
        visibleResultCount > 0
        ? visibleResultCount * resultRowHeight
          + (visibleResultCount - 1) * resultsView.spacing
        : 0

    // panel configuration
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

    // build and cache the application catalog
    function rebuildSearchEntries(): void {
        let entries = DesktopEntries.applications.values.concat(extraEntries)

        // sort applications alphabetically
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

        // create the initial list model
        allResults = entries.map(function(entry) {
            return { entry: entry }
        })

        refreshResults()
    }

    // refresh the displayed results
    function refreshResults(): void {
        searchTimer.stop()

        const query = searchField.text.trim()

        // show the complete catalog when search is empty
        if (query.length === 0) {
            results = allResults
        } else {
            // filter the cached catalog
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
        hideAnimation.stop()
        showAnimation.stop()

        closing = false

        searchField.text = ""
        refreshResults()

        visible = true

        backdrop.opacity = 0
        launcherCard.opacity = 0
        launcherCard.scale = 0.985

        Qt.callLater(function() {
            showAnimation.start()
            searchField.focusInput()
        })
    }

    // close launcher
    function close(): void {
        if (!visible || closing)
            return

        closing = true

        searchTimer.stop()
        showAnimation.stop()
        hideAnimation.start()
    }

    // toggle launcher
    function toggle(): void {
        if (visible && !closing)
            close()
        else
            open()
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

    // launcher ipc
    IpcHandler {
        target: "appLauncher"

        function toggle(): void { root.toggle() }
        function open(): void { root.open() }
        function close(): void { root.close() }
    }

    // background overlay
    Rectangle {
        id: backdrop

        anchors.fill: parent
        color: Theme.colors.color14

        MouseArea {
            anchors.fill: parent
            onClicked: root.close()
        }
    }

    // bottom-centered launcher container
    Item {
        id: centeredContainer

        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: parent.bottom
            bottomMargin: root.panelBottomMargin
        }

        width: Math.min(root.launcherWidth, parent.width - 48)
        height: launcherCard.height

        // launcher panel
        Rectangle {
            id: launcherCard

            width: parent.width
            height: contentColumn.implicitHeight + 28

            radius: 0
            topRightRadius: 16
            topLeftRadius: 16
            color: Theme.colors.color0

            opacity: 0
            scale: 0.985
            transformOrigin: Item.Bottom

            clip: true

            // smooth panel resizing
            Behavior on height {
                NumberAnimation {
                    duration: 160
                    easing.type: Easing.OutCubic
                }
            }

            // keep clicks inside the panel
            MouseArea {
                anchors.fill: parent
                onClicked: mouse.accepted = true
            }

            // launcher content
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

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter

                                text: "Try another search term"
                                color: Theme.colors.color8

                                font.family: Theme.fonts.font
                                font.pixelSize: 10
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

    // opening animation
    ParallelAnimation {
        id: showAnimation

        NumberAnimation {
            target: backdrop
            property: "opacity"
            from: 0
            to: 1
            duration: 130
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            target: launcherCard
            property: "opacity"
            from: 0
            to: 1
            duration: 150
            easing.type: Easing.OutCubic
        }

        NumberAnimation {
            target: launcherCard
            property: "scale"
            from: 0.985
            to: 1
            duration: 170
            easing.type: Easing.OutCubic
        }
    }

    // closing animation
    ParallelAnimation {
        id: hideAnimation

        NumberAnimation {
            target: backdrop
            property: "opacity"
            to: 0
            duration: 110
            easing.type: Easing.InCubic
        }

        NumberAnimation {
            target: launcherCard
            property: "opacity"
            to: 0
            duration: 110
            easing.type: Easing.InCubic
        }

        NumberAnimation {
            target: launcherCard
            property: "scale"
            to: 0.985
            duration: 110
            easing.type: Easing.InCubic
        }

        onFinished: {
            root.visible = false
            root.closing = false
        }
    }
}
