import QtQuick
import QtQuick.Layouts

import Quickshell

import "../constants"
import "../services"

Item {
    id: root
    required property ClockService clockService

    required property WeatherService weatherService

    Item {
        anchors.fill: parent

        anchors.topMargin: 5
        anchors.bottomMargin: 5
        anchors.leftMargin: 10
        anchors.rightMargin: 10

        RowLayout {
            anchors.fill: parent

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true

                Rectangle {
                    Layout.fillHeight: true
                    Layout.fillWidth: true
                    color: "transparent"
                    Text {
                        anchors.left: parent.left
                        anchors.top: parent.top

                        font.pixelSize: 18
                        font.family: "JetBrainsMono Nerd Font"
                        font.bold: true

                        color: Theme.primary2
                        text: String(clockService.hours).padStart(2, "0") + ":" + 
                            String(clockService.minutes).padStart(2, "0") + ":" +
                            String(clockService.seconds).padStart(2, "0") + " " + clockService.amPm
                    }
                }

                Rectangle {
                    Layout.fillHeight: true
                    Layout.fillWidth: true
                    color: "transparent"
                    Text {
                        anchors.left: parent.left
                        anchors.bottom: parent.bottom

                        color: Theme.text
                        font.pixelSize: 14
                        font.family: "JetBrainsMono Nerd Font"
                        text: clockService.dayOfWeek + ", " + 
                            clockService.monthName + " " + clockService.day
                    }
                }
            }

            RowLayout { // weather, sized to its content so it never covers the date
                Layout.fillHeight: true

                Image {
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 32

                    fillMode: Image.PreserveAspectFit
                    sourceSize: Qt.size(64, 64) // the assets are 512x512
                    source: root.weatherService.icon
                        ? Qt.resolvedUrl(`../assets/weather/${root.weatherService.icon}.png`)
                        : ""
                }

                Text {
                    color: Theme.primary
                    font.pixelSize: 18
                    font.bold: true
                    font.family: "JetBrainsMono Nerd Font"

                    text: root.weatherService.temperature
                }
            }

        }
    }
}
