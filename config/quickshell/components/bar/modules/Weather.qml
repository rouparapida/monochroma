
import QtQuick
import "../../../colors/currentTheme.js" as Theme

Item {
    id: root

    // configuration
    property string city: "Unknow"
    property int refreshInterval: 1800000
    property int maxCityWidth: 90

    // weather data
    property string temperature: "--"
    property string weatherIcon: ""
    property real latitude: 999
    property real longitude: 999

    // request control
    property bool requestPending: false
    property int cityRequestId: 0

    implicitWidth: contentRow.implicitWidth + 4
    implicitHeight: 30

    // retry after connection or API errors
    function scheduleRetry() {
        retryTimer.restart()
    }

    // geocoding
    function resolveCity() {
        if (root.requestPending)
            return

        if (!root.city || root.city.trim().length === 0) {
            console.log("Weather: city name is empty")
            scheduleRetry()
            return
        }

        root.requestPending = true

        const requestId = root.cityRequestId
        const xhr = new XMLHttpRequest()
        let finished = false

        function fail(reason) {
            if (finished)
                return

            finished = true

            if (requestId !== root.cityRequestId)
                return

            root.requestPending = false
            console.log("Weather geocoding error:", reason)
            root.scheduleRetry()
        }

        xhr.open(
            "GET",
            "https://geocoding-api.open-meteo.com/v1/search?name="
            + encodeURIComponent(root.city)
            + "&count=1&language=pt&format=json"
        )

        xhr.timeout = 10000

        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE || finished)
                return

            if (requestId !== root.cityRequestId) {
                finished = true
                return
            }

            if (xhr.status !== 200) {
                fail("HTTP " + xhr.status)
                return
            }

            try {
                const data = JSON.parse(xhr.responseText)

                if (!data.results || data.results.length === 0) {
                    fail("City not found")
                    return
                }

                finished = true
                root.requestPending = false

                root.latitude = data.results[0].latitude
                root.longitude = data.results[0].longitude

                root.fetchWeather()

            } catch (error) {
                fail(error)
            }
        }

        xhr.ontimeout = function() {
            fail("Request timeout")
        }

        xhr.onerror = function() {
            fail("Network error")
        }

        try {
            xhr.send()
        } catch (error) {
            fail(error)
        }
    }

    // weather request
    function fetchWeather() {
        if (root.requestPending)
            return

        if (root.latitude === 999 || root.longitude === 999)
            return

        root.requestPending = true

        const requestId = root.cityRequestId
        const xhr = new XMLHttpRequest()
        let finished = false

        function fail(reason) {
            if (finished)
                return

            finished = true

            if (requestId !== root.cityRequestId)
                return

            root.requestPending = false
            console.log("Weather request error:", reason)
            root.scheduleRetry()
        }

        xhr.open(
            "GET",
            "https://api.open-meteo.com/v1/forecast"
            + "?latitude=" + root.latitude
            + "&longitude=" + root.longitude
            + "&current=temperature_2m,weather_code"
            + "&timezone=auto"
        )

        xhr.timeout = 10000

        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE || finished)
                return

            if (requestId !== root.cityRequestId) {
                finished = true
                return
            }

            if (xhr.status !== 200) {
                fail("HTTP " + xhr.status)
                return
            }

            try {
                const data = JSON.parse(xhr.responseText)
                const current = data.current

                if (!current || current.temperature_2m === undefined) {
                    fail("Invalid weather response")
                    return
                }

                finished = true
                root.requestPending = false

                root.temperature = Math.round(
                    current.temperature_2m
                ).toString()

                root.weatherIcon = root.getWeatherIcon(
                    current.weather_code
                )

            } catch (error) {
                fail(error)
            }
        }

        xhr.ontimeout = function() {
            fail("Request timeout")
        }

        xhr.onerror = function() {
            fail("Network error")
        }

        try {
            xhr.send()
        } catch (error) {
            fail(error)
        }
    }

    // weather condition icons
    function getWeatherIcon(code) {
        if (code === 0)
            return ""

        if (code === 1 || code === 2)
            return ""

        if (code === 3)
            return ""

        if (code === 45 || code === 48)
            return ""

        if (code >= 51 && code <= 67)
            return ""

        if (code >= 71 && code <= 77)
            return ""

        if (code >= 80 && code <= 82)
            return ""

        if (code >= 85 && code <= 86)
            return ""

        if (code >= 95 && code <= 99)
            return ""

        return ""
    }

    // retry timer
    Timer {
        id: retryTimer

        interval: 30000
        repeat: false

        onTriggered: {
            if (root.requestPending)
                return

            if (root.latitude === 999 || root.longitude === 999)
                root.resolveCity()
            else
                root.fetchWeather()
        }
    }

    // automatic refresh
    Timer {
        interval: root.refreshInterval
        running: true
        repeat: true

        onTriggered: {
            if (root.requestPending)
                return

            if (root.latitude === 999 || root.longitude === 999)
                root.resolveCity()
            else
                root.fetchWeather()
        }
    }

    // reload when city changes
    onCityChanged: {
        cityRequestId++
        requestPending = false

        retryTimer.stop()

        latitude = 999
        longitude = 999
        temperature = "--"
        weatherIcon = ""

        resolveCity()
    }

    Component.onCompleted: resolveCity()

    // layout
    Row {
        id: contentRow

        anchors.centerIn: parent
        spacing: 6

        Text {
            anchors.verticalCenter: parent.verticalCenter

            text: root.weatherIcon
            color: Theme.colors.color1

            font.family: Theme.fonts.nerdFont
            font.pixelSize: 12

            Behavior on color {
                ColorAnimation {
                    duration: 150
                    easing.type: Easing.OutCubic
                }
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter

            text: root.temperature + "°"
            color: Theme.colors.color1

            font.family: Theme.fonts.font
            font.pixelSize: 11
            font.weight: Font.DemiBold

            Behavior on color {
                ColorAnimation {
                    duration: 150
                    easing.type: Easing.OutCubic
                }
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter

            text: root.city
            color: Theme.colors.color11

            font.family: Theme.fonts.font
            font.pixelSize: 11

            width: Math.min(implicitWidth, root.maxCityWidth)
            elide: Text.ElideRight

            Behavior on color {
                ColorAnimation {
                    duration: 150
                    easing.type: Easing.OutCubic
                }
            }
        }
    }
}
