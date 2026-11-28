import QtQuick
import QtQuick.Layouts

import Quickshell
import "../modules"
import "../constants"
import "../services"

PanelWindow {
    id: networkWindow
    color: "transparent"
    implicitWidth: 500
    implicitHeight: 1000

    required property NetworkService networkService

    visible: false

    Rectangle {
        width: 250
        height: 325
        anchors.centerIn: parent

        color: Qt.alpha(Theme.base0, 0.8)
        radius: 50

        ListView {
            anchors.fill: parent
            model: networkWindow.networkService.devices

            delegate: Rectangle {
                id: device

                width: parent.width
                height: 150
                color: "transparent"

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        color: Theme.base2
                        Text {
                            anchors.centerIn: parent

                            font.pixelSize: 20
                            font.family: Theme.fontFamily
                            font.bold: true

                            color: Theme.text
                            text: modelData.name
                        }
                    }
                    ListView {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        model: modelData.networks

                        delegate: Rectangle {
                            width: parent.width
                            height: 40
                            color: Theme.base1
                            Text {
                                anchors.centerIn: parent

                                font.pixelSize: 18
                                text: ">" + modelData.name
                                color: Theme.text
                            }
                        }
                    }
                }
            }
        }
    }
}
