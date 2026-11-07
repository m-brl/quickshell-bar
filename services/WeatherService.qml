import QtQuick

Item {
    id: root

    // open-meteo only updates every 15 minutes, no need to poll faster
    property int refreshInterval: 300 * 1000

    property real latitude: 45.7640
    property real longitude: 4.8357

    property string temperature: ""
    property int weatherCode: -1
    property bool isDay: true

    // Name of the matching image in assets/weather, empty until the first fetch
    readonly property string icon: iconFor(weatherCode, isDay)

    // code is a WMO weather code, see https://open-meteo.com/en/docs#weather_variable_documentation
    function iconFor(code, day) {
        if (code < 0) return ""
        if (code <= 1) return day ? "sun" : "moon" // clear, mainly clear
        if (code === 2) return day ? "sun_cloud" : "moon_cloud" // partly cloudy
        if (code === 3 || code === 45 || code === 48) return "cloud" // overcast, fog
        if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) return "rain" // drizzle, rain, showers
        if ((code >= 71 && code <= 77) || code === 85 || code === 86) return "snow" // snow, snow showers
        if (code >= 95 && code <= 99) return "cloud_thunder" // thunderstorm
        return "thermometer"
    }

    function refresh() {
        let url = `https://api.open-meteo.com/v1/forecast?latitude=${root.latitude}&longitude=${root.longitude}&current=temperature_2m,weather_code,is_day&timezone=auto`

        let xhr = new XMLHttpRequest()
        xhr.open("GET", url)
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE || xhr.status !== 200) return
            try {
                let current = JSON.parse(xhr.responseText).current
                root.temperature = Math.round(current.temperature_2m) + "°C"
                root.weatherCode = current.weather_code
                root.isDay = current.is_day === 1
            } catch (e) {
            }
        }
        xhr.send()
    }

    Timer {
        id: refreshTimer
        interval: root.refreshInterval
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
