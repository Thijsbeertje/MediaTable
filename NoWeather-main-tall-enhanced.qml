import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    // Tall desktop-first proportions for a left-side widget column.
    width: 330
    height: 800
    Layout.minimumWidth: 320
    Layout.minimumHeight: 650

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    property var currentWeather: null
    property var hourlyWeather: null
    property var dailyWeather: null
    property var hourlyCards: []
    property var dailyCards: []
    property string resolvedLocation: ""
    property string lastUpdated: ""
    property string errorMessage: ""
    property bool loading: false
    property int requestSerial: 0

    readonly property string locationQuery: String(Plasmoid.configuration.location || "").trim()
    readonly property string temperatureUnit: String(Plasmoid.configuration.temperatureUnit || "celsius")
    readonly property string windSpeedUnit: String(Plasmoid.configuration.windSpeedUnit || "kmh")
    readonly property int refreshMinutes: Number(Plasmoid.configuration.refreshMinutes || 20)
    readonly property string temperatureSuffix: temperatureUnit === "fahrenheit" ? "°F" : "°C"
    readonly property string windSuffix: windSpeedUnit === "kmh" ? "km/h" : (windSpeedUnit === "ms" ? "m/s" : (windSpeedUnit === "mph" ? "mph" : "kn"))

    Plasmoid.title: "No Weather"
    toolTipMainText: currentWeather ? weatherDescription(Number(currentWeather.weather_code)) : "No Weather"
    toolTipSubText: currentWeather ? formatTemperature(currentWeather.temperature_2m) + " · " + resolvedLocation : "Configure a location to get started"

    compactRepresentation: Item {
        Layout.preferredWidth: 116
        Layout.preferredHeight: 34

        RowLayout {
            anchors.fill: parent
            spacing: 5
            WeatherGlyph {
                Layout.preferredWidth: 28
                Layout.preferredHeight: 28
                weatherCode: root.currentWeather ? Number(root.currentWeather.weather_code) : 3
                isDay: root.currentWeather ? Number(root.currentWeather.is_day) === 1 : true
            }
            Text {
                Layout.fillWidth: true
                text: root.currentWeather ? root.formatTemperature(root.currentWeather.temperature_2m) : "—" + root.temperatureSuffix
                color: "#ECEDEB"
                font.pixelSize: 15
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Rectangle {
                width: 4
                height: 4
                radius: 2
                color: "#D71921"
                visible: root.loading
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: plasmoid.expanded = !plasmoid.expanded
        }
    }

    fullRepresentation: Item {
        Layout.minimumWidth: 320
        Layout.minimumHeight: 650
        Layout.preferredWidth: 330
        Layout.preferredHeight: 800

        Rectangle {
            id: panel
            anchors.fill: parent
            radius: 18
            color: "#0A0C0D"
            border.width: 1
            border.color: "#34393C"
            clip: true

            Canvas {
                anchors.fill: parent
                opacity: 0.8
                onPaint: {
                    const ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    for (let y = 16; y < height; y += 14) {
                        for (let x = 16; x < width; x += 14) {
                            const edgeFade = Math.max(0, 1 - Math.abs(x - width * 0.78) / (width * 0.85));
                            ctx.fillStyle = "rgba(150,160,164," + (0.08 + edgeFade * 0.10) + ")";
                            ctx.beginPath();
                            ctx.arc(x, y, 1.05, 0, Math.PI * 2);
                            ctx.fill();
                        }
                    }
                    ctx.strokeStyle = "rgba(190,198,200,0.12)";
                    ctx.lineWidth = 1;
                    ctx.beginPath();
                    ctx.arc(width + 26, height * 0.27, 128, Math.PI * 0.58, Math.PI * 1.48);
                    ctx.stroke();
                    ctx.beginPath();
                    ctx.arc(width + 26, height * 0.27, 144, Math.PI * 0.58, Math.PI * 1.48);
                    ctx.stroke();
                }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 9

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 18
                    Text {
                        text: "NO WEATHER  /  001"
                        color: "#A1A7AA"
                        font.family: "monospace"
                        font.pixelSize: 10
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.2
                    }
                    Item { Layout.fillWidth: true }
                    Rectangle { width: 5; height: 5; radius: 3; color: root.loading ? "#D71921" : (root.currentWeather ? "#7C8589" : "#D71921") }
                    Text {
                        text: root.loading ? "SYNCING" : (root.currentWeather ? "LIVE DATA" : "SETUP")
                        color: "#7F878B"
                        font.family: "monospace"
                        font.pixelSize: 9
                        font.letterSpacing: 0.8
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: "#303538" }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 142
                    spacing: 4

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 2
                        Text {
                            text: root.currentWeather ? root.formatTemperature(root.currentWeather.temperature_2m) : "—" + root.temperatureSuffix
                            color: "#F0F1EF"
                            font.pixelSize: 62
                            font.weight: Font.Light
                            font.letterSpacing: -2.0
                        }
                        Text {
                            text: root.currentWeather ? root.weatherDescription(Number(root.currentWeather.weather_code)) : "Awaiting forecast"
                            color: "#E4E6E4"
                            font.pixelSize: 18
                            font.weight: Font.Medium
                        }
                        Text {
                            text: root.currentWeather ? root.resolvedLocation.toUpperCase() : (root.locationQuery.length > 0 ? "LOOKING UP LOCATION" : "ADD A LOCATION IN SETTINGS")
                            color: "#828A8E"
                            font.family: "monospace"
                            font.pixelSize: 9
                            font.letterSpacing: 1.0
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }

                    WeatherGlyph {
                        Layout.preferredWidth: 118
                        Layout.preferredHeight: 118
                        weatherCode: root.currentWeather ? Number(root.currentWeather.weather_code) : 3
                        isDay: root.currentWeather ? Number(root.currentWeather.is_day) === 1 : true
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: "#303538" }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 54
                    spacing: 0
                    Repeater {
                        model: [
                            { label: "FEELS LIKE", value: root.currentWeather ? root.formatTemperature(root.currentWeather.apparent_temperature) : "—" },
                            { label: "HUMIDITY", value: root.currentWeather ? Math.round(Number(root.currentWeather.relative_humidity_2m)) + "%" : "—" },
                            { label: "WIND", value: root.currentWeather ? Math.round(Number(root.currentWeather.wind_speed_10m)) + " " + root.windSuffix : "—" },
                            { label: "UV INDEX", value: root.currentWeather && root.currentWeather.uv_index !== undefined ? Number(root.currentWeather.uv_index).toFixed(1) : "—" }
                        ]
                        delegate: Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Column {
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 5
                                Text { text: modelData.label; color: "#788084"; font.family: "monospace"; font.pixelSize: 9; font.letterSpacing: 0.8 }
                                Text { text: modelData.value; color: "#E6E8E6"; font.pixelSize: 16; font.weight: Font.Medium }
                            }
                        }
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: "#303538" }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 16
                    Text { text: "HOURLY FORECAST"; color: "#8A9296"; font.family: "monospace"; font.pixelSize: 10; font.weight: Font.DemiBold; font.letterSpacing: 1.0 }
                    Item { Layout.fillWidth: true }
                    Text { text: "NEXT 6H"; color: "#D71921"; font.family: "monospace"; font.pixelSize: 9; font.letterSpacing: 0.7 }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 60
                    Layout.minimumHeight: 60
                    spacing: 0
                    Repeater {
                        model: root.hourlyCards
                        delegate: Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true
                            Column {
                                anchors.centerIn: parent
                                spacing: 1
                                Text { text: modelData.time; color: "#81898D"; font.pixelSize: 9; anchors.horizontalCenter: parent.horizontalCenter }
                                WeatherGlyph {
                                    width: 24
                                    height: 24
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    weatherCode: modelData.code
                                }
                                Text { text: modelData.temperature; color: "#ECEDEB"; font.pixelSize: 11; font.weight: Font.Medium; anchors.horizontalCenter: parent.horizontalCenter }
                                Text { text: modelData.precipitation >= 0 ? modelData.precipitation + "%" : ""; color: "#D71921"; font.family: "monospace"; font.pixelSize: 8; anchors.horizontalCenter: parent.horizontalCenter }
                            }
                        }
                    }
                    Text {
                        visible: root.hourlyCards.length === 0 && !root.loading && root.locationQuery.length > 0
                        text: root.errorMessage || "Forecast unavailable"
                        color: "#90979A"
                        font.pixelSize: 10
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: "#303538" }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 16
                    spacing: 5

                    Text {
                        Layout.minimumWidth: 122
                        Layout.preferredWidth: 122
                        Layout.maximumWidth: 122
                        text: "7 DAY OUTLOOK"
                        color: "#8A9296"
                        font.family: "monospace"
                        font.pixelSize: 10
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.0
                    }
                    Text {
                        Layout.minimumWidth: 36
                        Layout.preferredWidth: 36
                        Layout.maximumWidth: 36
                        text: "RAIN"
                        color: "#7FAFC5"
                        font.family: "monospace"
                        font.pixelSize: 8
                        horizontalAlignment: Text.AlignHCenter
                    }
                    Text {
                        Layout.minimumWidth: 50
                        Layout.preferredWidth: 50
                        Layout.maximumWidth: 50
                        text: "WIND"
                        color: "#8A9296"
                        font.family: "monospace"
                        font.pixelSize: 8
                        horizontalAlignment: Text.AlignHCenter
                    }
                    Text {
                        Layout.minimumWidth: 36
                        Layout.preferredWidth: 36
                        Layout.maximumWidth: 36
                        text: "HIGH"
                        color: "#8A9296"
                        font.family: "monospace"
                        font.pixelSize: 8
                        horizontalAlignment: Text.AlignHCenter
                    }
                    Text {
                        Layout.minimumWidth: 36
                        Layout.preferredWidth: 36
                        Layout.maximumWidth: 36
                        text: "LOW"
                        color: "#8A9296"
                        font.family: "monospace"
                        font.pixelSize: 8
                        horizontalAlignment: Text.AlignHCenter
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 7 * 40
                    Layout.minimumHeight: 7 * 40
                    spacing: 0

                    Repeater {
                        model: root.dailyCards

                        delegate: Item {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 40
                            Layout.minimumHeight: 40
                            Layout.maximumHeight: 40

                            RowLayout {
                                anchors.fill: parent
                                anchors.bottomMargin: 1
                                spacing: 5

                                Text {
                                    Layout.minimumWidth: 35
                                    Layout.preferredWidth: 35
                                    Layout.maximumWidth: 35
                                    Layout.alignment: Qt.AlignVCenter
                                    text: modelData.day
                                    color: "#A3AAAD"
                                    font.family: "monospace"
                                    font.pixelSize: 10
                                    font.weight: Font.DemiBold
                                }
                                WeatherGlyph {
                                    Layout.minimumWidth: 22
                                    Layout.preferredWidth: 22
                                    Layout.maximumWidth: 22
                                    Layout.preferredHeight: 22
                                    Layout.alignment: Qt.AlignVCenter
                                    weatherCode: modelData.code
                                }
                                Text {
                                    Layout.minimumWidth: 55
                                    Layout.preferredWidth: 55
                                    Layout.maximumWidth: 55
                                    Layout.alignment: Qt.AlignVCenter
                                    text: root.weatherDescription(modelData.code)
                                    color: "#81898D"
                                    font.pixelSize: 10
                                    elide: Text.ElideRight
                                }
                                Text {
                                    Layout.minimumWidth: 36
                                    Layout.preferredWidth: 36
                                    Layout.maximumWidth: 36
                                    Layout.alignment: Qt.AlignVCenter
                                    text: modelData.rain >= 0 ? modelData.rain + "%" : "—"
                                    color: "#7FAFC5"
                                    font.family: "monospace"
                                    font.pixelSize: 10
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                                Text {
                                    Layout.minimumWidth: 50
                                    Layout.preferredWidth: 50
                                    Layout.maximumWidth: 50
                                    Layout.alignment: Qt.AlignVCenter
                                    text: modelData.wind >= 0 ? modelData.wind + " " + root.windSuffix : "—"
                                    color: "#9AA3A6"
                                    font.pixelSize: 9
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                                Text {
                                    Layout.minimumWidth: 36
                                    Layout.preferredWidth: 36
                                    Layout.maximumWidth: 36
                                    Layout.alignment: Qt.AlignVCenter
                                    text: modelData.high
                                    color: "#ECEDEB"
                                    font.pixelSize: 10
                                    font.weight: Font.DemiBold
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                                Text {
                                    Layout.minimumWidth: 36
                                    Layout.preferredWidth: 36
                                    Layout.maximumWidth: 36
                                    Layout.alignment: Qt.AlignVCenter
                                    text: modelData.low
                                    color: "#777F83"
                                    font.pixelSize: 10
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }

                            Rectangle {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                height: 1
                                color: "#202629"
                                visible: index < root.dailyCards.length - 1
                            }
                        }
                    }

                    Text {
                        visible: root.dailyCards.length === 0 && !root.loading && root.locationQuery.length > 0
                        text: root.errorMessage || "Daily forecast unavailable"
                        color: "#90979A"
                        font.pixelSize: 10
                    }
                }

                Item { Layout.fillHeight: true; Layout.minimumHeight: 2 }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 24
                    Text {
                        text: root.errorMessage.length > 0 ? root.errorMessage : (root.currentWeather ? "OPEN-METEO  ·  " + root.lastUpdated : "SET YOUR LOCATION IN WIDGET SETTINGS")
                        color: root.errorMessage.length > 0 ? "#D71921" : "#626A6E"
                        font.family: "monospace"
                        font.pixelSize: 8
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    Rectangle {
                        implicitWidth: 26
                        implicitHeight: 24
                        radius: 5
                        color: refreshMouse.containsMouse ? "#252B2E" : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "↻"
                            color: "#AEB5B8"
                            font.pixelSize: 17
                        }

                        MouseArea {
                            id: refreshMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.refreshWeather()
                        }
                    }
                }
            }
        }
    }

    function formatTemperature(value) {
        if (value === undefined || value === null || isNaN(Number(value))) return "—°";
        return Math.round(Number(value)) + temperatureSuffix;
    }

    function weatherDescription(code) {
        if (code === 0) return "Clear sky";
        if (code === 1) return "Mostly clear";
        if (code === 2) return "Partly cloudy";
        if (code === 3) return "Overcast";
        if (code === 45 || code === 48) return "Foggy";
        if (code >= 51 && code <= 57) return "Drizzle";
        if (code >= 61 && code <= 67) return "Rain";
        if (code >= 71 && code <= 77) return "Snow";
        if (code >= 80 && code <= 82) return "Rain showers";
        if (code === 85 || code === 86) return "Snow showers";
        if (code === 95 || code === 96 || code === 99) return "Thunderstorm";
        return "Conditions unavailable";
    }

    function refreshWeather() {
        requestSerial += 1;
        const serial = requestSerial;
        if (locationQuery.length < 2) {
            currentWeather = null;
            hourlyWeather = null;
            dailyWeather = null;
            hourlyCards = [];
            dailyCards = [];
            resolvedLocation = "";
            errorMessage = "";
            loading = false;
            return;
        }

        loading = true;
        errorMessage = "";
        const geo = new XMLHttpRequest();
        const geoUrl = "https://geocoding-api.open-meteo.com/v1/search?name=" + encodeURIComponent(locationQuery) + "&count=1&language=en&format=json";
        geo.open("GET", geoUrl);
        geo.timeout = 15000;
        geo.onreadystatechange = function() {
            if (geo.readyState !== XMLHttpRequest.DONE || serial !== requestSerial) return;
            if (geo.status < 200 || geo.status >= 300) {
                loading = false;
                errorMessage = "Location lookup failed";
                return;
            }
            let result;
            try { result = JSON.parse(geo.responseText); }
            catch (e) { loading = false; errorMessage = "Invalid location response"; return; }
            if (!result.results || result.results.length === 0) {
                loading = false;
                errorMessage = "Location not found";
                return;
            }
            const place = result.results[0];
            resolvedLocation = place.name + (place.admin1 ? ", " + place.admin1 : "") + (place.country ? " · " + place.country : "");
            loadForecast(place.latitude, place.longitude, serial);
        };
        geo.ontimeout = function() { if (serial === requestSerial) { loading = false; errorMessage = "Location lookup timed out"; } };
        geo.send();
    }

    function loadForecast(latitude, longitude, serial) {
        const currentFields = "temperature_2m,relative_humidity_2m,apparent_temperature,is_day,precipitation,weather_code,wind_speed_10m,wind_direction_10m,uv_index";
        const hourlyFields = "temperature_2m,precipitation_probability,weather_code";
        const dailyFields = "weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max,wind_speed_10m_max";
        const url = "https://api.open-meteo.com/v1/forecast?latitude=" + latitude
            + "&longitude=" + longitude
            + "&current=" + currentFields
            + "&hourly=" + hourlyFields
            + "&daily=" + dailyFields
            + "&timezone=auto&forecast_days=7"
            + "&temperature_unit=" + encodeURIComponent(temperatureUnit)
            + "&wind_speed_unit=" + encodeURIComponent(windSpeedUnit);

        const request = new XMLHttpRequest();
        request.open("GET", url);
        request.timeout = 20000;
        request.onreadystatechange = function() {
            if (request.readyState !== XMLHttpRequest.DONE || serial !== requestSerial) return;
            loading = false;
            if (request.status < 200 || request.status >= 300) {
                errorMessage = "Weather service unavailable";
                return;
            }
            let data;
            try { data = JSON.parse(request.responseText); }
            catch (e) { errorMessage = "Invalid weather response"; return; }
            if (!data.current || !data.hourly || !data.daily) {
                errorMessage = "Incomplete forecast received";
                return;
            }
            currentWeather = data.current;
            hourlyWeather = data.hourly;
            dailyWeather = data.daily;
            buildForecastCards();
            lastUpdated = new Date().toLocaleTimeString(Qt.locale(), "HH:mm");
            errorMessage = "";
        };
        request.ontimeout = function() { if (serial === requestSerial) { loading = false; errorMessage = "Weather request timed out"; } };
        request.send();
    }

    function buildForecastCards() {
        const hours = [];
        if (hourlyWeather && hourlyWeather.time) {
            let startIndex = 0;
            const currentHour = String(currentWeather.time).slice(0, 13);
            for (let i = 0; i < hourlyWeather.time.length; ++i) {
                if (String(hourlyWeather.time[i]).slice(0, 13) >= currentHour) { startIndex = i; break; }
            }
            for (let i = startIndex; i < Math.min(startIndex + 6, hourlyWeather.time.length); ++i) {
                hours.push({
                    time: String(hourlyWeather.time[i]).slice(11, 16),
                    temperature: Math.round(Number(hourlyWeather.temperature_2m[i])) + temperatureSuffix,
                    code: Number(hourlyWeather.weather_code[i]),
                    precipitation: hourlyWeather.precipitation_probability && hourlyWeather.precipitation_probability[i] !== null
                        ? Math.round(Number(hourlyWeather.precipitation_probability[i])) : -1
                });
            }
        }
        hourlyCards = hours;

        const days = [];
        if (dailyWeather && dailyWeather.time) {
            for (let i = 0; i < dailyWeather.time.length; ++i) {
                const date = new Date(String(dailyWeather.time[i]) + "T12:00:00");
                days.push({
                    day: i === 0 ? "TODAY" : date.toLocaleDateString(Qt.locale(), "ddd").toUpperCase(),
                    code: Number(dailyWeather.weather_code[i]),
                    rain: dailyWeather.precipitation_probability_max && dailyWeather.precipitation_probability_max[i] !== null
                        ? Math.round(Number(dailyWeather.precipitation_probability_max[i])) : -1,
                    wind: dailyWeather.wind_speed_10m_max && dailyWeather.wind_speed_10m_max[i] !== null
                        ? Math.round(Number(dailyWeather.wind_speed_10m_max[i])) : -1,
                    high: Math.round(Number(dailyWeather.temperature_2m_max[i])) + temperatureSuffix,
                    low: Math.round(Number(dailyWeather.temperature_2m_min[i])) + temperatureSuffix
                });
            }
        }
        dailyCards = days;
    }

    Timer {
        interval: Math.max(5, root.refreshMinutes) * 60 * 1000
        repeat: true
        running: true
        onTriggered: root.refreshWeather()
    }

    Connections {
        target: Plasmoid.configuration
        function onLocationChanged() { root.refreshWeather(); }
        function onTemperatureUnitChanged() { root.refreshWeather(); }
        function onWindSpeedUnitChanged() { root.refreshWeather(); }
        function onRefreshMinutesChanged() { root.refreshWeather(); }
    }

    Component.onCompleted: refreshWeather()
}