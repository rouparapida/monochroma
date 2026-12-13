import QtQuick
import "../../../colors/currentTheme.js" as Theme

Item {
    id: root

    // configuration
    property string city: "Curitiba"
    property int refreshInterval: 1800000
    property int maxCityWidth: 90

    // weather data
    property string temperature: "--"
    property string weatherIcon: ""
    property real latitude: 999
    property real longitude: 999

    implicitWidth: contentRow.implicitWidth + 4
    implicitHeight: 30

    // geocoding
    function resolveCity() {
        const xhr = new XMLHttpRequest()

        xhr.open(
            "GET",
            "https://geocoding-api.open-meteo.com/v1/search?name="
            + encodeURIComponent(root.city)
            + "&count=1&language=pt&format=json"
        )

        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return

            if (xhr.status !== 200)
                return

            try {
                const data = JSON.parse(xhr.responseText)

                if (!data.results || data.results.length === 0)
                    return

                root.latitude = data.results[0].latitude
                root.longitude = data.results[0].longitude

                fetchWeather()
            } catch (error) {
                console.log("Weather geocoding error:", error)
            }
        }

        xhr.send()
    }

    // weather request
    function fetchWeather() {
        if (latitude === 999 || longitude === 999)
            return

        const xhr = new XMLHttpRequest()

        xhr.open(
            "GET",
            "https://api.open-meteo.com/v1/forecast"
            + "?latitude=" + latitude
            + "&longitude=" + longitude
            + "&current=temperature_2m,weather_code"
            + "&timezone=auto"
        )

        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return

            if (xhr.status !== 200)
                return

            try {
                const data = JSON.parse(xhr.responseText)
                const current = data.current

                root.temperature = Math.round(
                    current.temperature_2m
                ).toString()

                root.weatherIcon = getWeatherIcon(
                    current.weather_code
                )

            } catch (error) {
                console.log("Weather request error:", error)
            }
        }

        xhr.send()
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

    // automatic refresh
    Timer {
        interval: root.refreshInterval
        running: true
        repeat: true
        onTriggered: {
            if (root.latitude === 999)
                root.resolveCity()
            else
                root.fetchWeather()
        }
    }

    // reload when city changes
    onCityChanged: {
        latitude = 999
        longitude = 999
        temperature = "--"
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
