import Quickshell
import Quickshell.Io

import QtQuick
import QtQuick.Layouts

import "./modules"
import "./components"
import "./services"
import "./osd"
import "./windows"
import "./constants"

ShellRoot {
    id: root

    ClockService {
        id: clockServiceBackend
    }

    BatteryService {
        id: batteryServiceBackend
    }

    EmailService {
        id: emailServiceBackend
    }

    AudioService {
        id: audioServiceBackend
        onSinkUpdated: soundOsd.triggerOsd()
    }

    WeatherService {
        id: weatherServiceBackend
    }

    NetworkService {
        id: networkServiceBackend
        scanning: networkWindow.visible
    }

    BluetoothService {
        id: bluetoothServiceBackend
    }

    PlayerService {
        id: playerServiceBackend
    }

    WorkspaceService {
        id: workspaceServiceBackend
    }

    SessionService {
        id: sessionServiceBackend
    }

    ClipboardService {
        id: clipboardServiceBackend
        watching: clipboardWindow.visible
    }

    SoundOsd {
        id: soundOsd
        audioService: audioServiceBackend
    }


    ClockWindow {
        id: clockWindow
        clockService: clockServiceBackend
    }

    NetworkWindow {
        id: networkWindow
        networkService: networkServiceBackend
    }

    ClipboardWindow {
        id: clipboardWindow
        clipboardService: clipboardServiceBackend
    }

    Variants {
        model: Quickshell.screens
        delegate: PanelWindow {
            id: panelWindow

            property var modelData
            screen: modelData

            anchors {
                top: true
                left: true
                right: true
            }
            implicitHeight: 60
            color: "transparent"

            Item { // full bar
                anchors.fill: parent
                anchors.topMargin: 10
                anchors.leftMargin: 10
                anchors.rightMargin: 10

                RowLayout { // left
                    anchors.left: parent.left
                    height: parent.height

                    Rectangle {
                        Layout.fillHeight: true
                        Layout.preferredWidth: hyprlandWSModule.implicitWidth + 20
                        color: Theme.base0
                        radius: 5

                        HyprlandWSModule {
                            id: hyprlandWSModule
                            anchors.fill: parent
                            workspaceService: workspaceServiceBackend
                        }
                    }

                    Rectangle {
                        id: mic

                        Layout.fillHeight: true
                        Layout.preferredWidth: 50
                        color: Theme.base0
                        radius: 5
                        visible: audioServiceBackend.isMicInUse

                        Text {
                            anchors.centerIn: parent
                            text: "󰍬"
                            color: Theme.red
                            font.pixelSize: 20
                            font.family: Theme.fontFamily
                        }
                    }
                }

                RowLayout { // mid
                    anchors.centerIn: parent
                    height: parent.height

                    Rectangle {
                        Layout.fillHeight: true
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: 300
                        color: Theme.base0
                        radius: 5

                        PlayerModule {
                            playerService: playerServiceBackend
                        }
                    }
                    Rectangle {
                        Layout.fillHeight: true
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: 300
                        color: Theme.base0
                        radius: 5

                        ClockModule {
                            anchors.fill: parent
                            clockService: clockServiceBackend
                            weatherService: weatherServiceBackend
                        }
                    }
                }

                Rectangle { // right
                    anchors.right: parent.right
                    height: parent.height
                    color: Theme.base0
                    radius: 5
                    width: rightLayout.implicitWidth + 20

                    RowLayout { // right
                        id: rightLayout

                        spacing: 10
                        anchors.fill: parent
                        anchors.topMargin: 6
                        anchors.bottomMargin: 6
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10

                        Rectangle {
                            Layout.preferredWidth: 100
                            Layout.fillHeight: true
                            radius: 5
                            color: Theme.primary

                            EmailModule {
                                anchors.fill: parent
                                emailService: emailServiceBackend
                            }
                        }

                        Item { // Network
                            Layout.preferredWidth: 70
                            Layout.fillHeight: true

                            NetworkModule {
                                id: networkModule
                                anchors.fill: parent
                                networkService: networkServiceBackend
                            }

                            Tooltip {
                                id: networkTooltip
                                text: networkServiceBackend.signalStrength >= 0
                                    ? networkServiceBackend.signalStrength + "%"
                                    : networkServiceBackend.connected ? networkServiceBackend.device.name : "N/A"
                                visible: networkModule.hovered
                                anchor.item: networkModule
                                anchor.edges: Edges.Bottom
                                anchor.gravity: Edges.Bottom
                            }
                        }

                        Item { // Bluetooth
                            Layout.preferredWidth: 70
                            Layout.fillHeight: true

                            BluetoothModule {
                                anchors.fill: parent
                                bluetoothService: bluetoothServiceBackend
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: bluetoothServiceBackend.openManager()
                            }
                        }


                        Item { // Sound
                            id: sound
                            Layout.preferredWidth: 70
                            Layout.fillHeight: true

                            SoundModule {
                                anchors.fill: parent
                                audioService: audioServiceBackend
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: audioServiceBackend.openMixer()
                            }
                        }

                        Item { // battery
                            id: battery
                            Layout.preferredWidth: 70
                            Layout.fillHeight: true

                            BatteryModule {
                                anchors.fill: parent
                                batteryService: batteryServiceBackend
                            }

                            BatteryWindow {
                                id: batteryWindow
                                batteryService: batteryServiceBackend
                                sessionService: sessionServiceBackend

                                anchor.window: panelWindow
                                anchor.item: battery
                                anchor.edges: Edges.Bottom | Edges.Right
                                anchor.gravity: Edges.Bottom | Edges.Left
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    batteryWindow.toggle()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
