import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes

import Quickshell
import Quickshell.Io
import Quickshell.Wayland

import "../constants"
import "../components"
import "../services"
import "../utils.js" as Utils

PopupWindow {
    id: root

    required property BatteryService batteryService
    required property SessionService sessionService

    enum RingMode {
        Battery,
        Fan
    }
    property int mode: BatteryWindow.RingMode.Fan

    readonly property var profiles: [
        {
            name: "performance",
            label: "󰈐 Perform"
        },
        {
            name: "balanced",
            label: "󰗑 Balance"
        },
        {
            name: "power-saver",
            label: "󰌪 Saver"
        }
    ]
    readonly property int currentIndex: profiles.findIndex(p => p.name === root.batteryService.shownProfile)

    visible: false
    color: "transparent"
    implicitWidth: 1000
    implicitHeight: 750

    property bool anim: false

    function toggle() {
        if (root.anim) {
            root.deactivate();
        } else {
            root.activate();
        }
    }

    function activate() {
        root.anim = true;
        root.visible = true;
    }

    function deactivate() {
        root.anim = false;
        hideTimer.start();
    }

    Timer {
        id: hideTimer
        interval: 200
        onTriggered: root.visible = false
    }

    readonly property string stateText: root.batteryService.state === "Full" ? "Fully Charged" : root.batteryService.state

    property real animatedValue: {
        switch (root.mode) {
            case BatteryWindow.RingMode.Battery:
                return root.batteryService.percentage
            case BatteryWindow.RingMode.Fan:
                return root.batteryService.fanSpeed * 100 / 917400
        }
    }

    Behavior on animatedValue {
        NumberAnimation {
            duration: 1200
            easing.type: Easing.OutCubic
        }
    }

    readonly property string timeRemainingText: {
        var battery = root.batteryService;
        if (battery.timeToFull > 0)
        return Utils.formatDuration(battery.timeToFull) + " until full";
        if (battery.timeToEmpty > 0)
        return Utils.formatDuration(battery.timeToEmpty) + " remaining";
        return "";
    }

    Item {
        id: popupContent
        anchors.fill: parent
        anchors.topMargin: 10

        transformOrigin: Item.Top
        scale: root.anim ? 1.0 : 0.85
        opacity: root.anim ? 1.0 : 0.0

        Behavior on scale {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutBack
                easing.overshoot: 1.3
            }
        }
        Behavior on opacity {
            NumberAnimation {
                duration: 150
            }
        }

        Rectangle {
            id: background
            anchors.fill: parent
            radius: 15
            color: Theme.base0
        }

        MouseArea {
            anchors.fill: background
            onClicked: {
                root.toggle();
            }
        }

        ColumnLayout {
            id: content
            anchors.fill: parent

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 200

                RowLayout {
                    anchors.fill: parent

                    Graph {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 200
                        floor: 15
                        history: root.batteryService.powerHistory
                    }

                    Graph {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 200
                        floor: 15
                        history: root.batteryService.powerHistory
                    }
                }
            }

            RowLayout { // RING
                Layout.fillWidth: true
                Layout.preferredHeight: 250

                Item {
                    Layout.preferredHeight: 50
                    Layout.preferredWidth: 50
                    Text {
                        anchors.centerIn: parent
                        font.family: Theme.fontFamily
                        font.pixelSize: 20
                        color: Theme.text
                        text: "󰁍"
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            root.mode = (root.mode + 1) % 2
                        }
                    }
                }

                RingComponent { // battery
                    Layout.fillWidth: true
                    Layout.preferredHeight: 250
                    visible: root.mode === BatteryWindow.RingMode.Battery
                    value: root.animatedValue
                    title: "󰁹 " + Math.round(root.animatedValue * 100) + "%"
                    subtitle: root.stateText.toUpperCase()
                    content: root.timeRemainingText
                }

                RingComponent { // fan speed
                    Layout.fillWidth: true
                    Layout.preferredHeight: 250
                    visible: root.mode === BatteryWindow.RingMode.Fan
                    value: root.animatedValue
                    title: "󰈐 " + Math.round(root.animatedValue * 100) + "%"
                    subtitle: `${root.batteryService.fanSpeed} RPM`
                }

                Item {
                    Layout.preferredHeight: 50
                    Layout.preferredWidth: 50
                    Text {
                        anchors.centerIn: parent
                        font.family: Theme.fontFamily
                        font.pixelSize: 20
                        color: Theme.text
                        text: "󰁔"
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            root.mode = (root.mode + 1) % 2
                        }
                    }
                }
            }


            Rectangle {
                Layout.preferredHeight: 60
                Layout.fillWidth: true
                Layout.leftMargin: 25
                Layout.rightMargin: 25
                color: "transparent"

                RowLayout {
                    anchors.fill: parent
                    spacing: 20

                    Repeater {
                        model: [
                            {
                                icon: "󰌾",
                                label: "Lock",
                                action: "lock"
                            },
                            {
                                icon: "󰒲",
                                label: "Sleep",
                                action: "suspend"
                            },
                            {
                                icon: "󰜉",
                                label: "Reboot",
                                action: "reboot"
                            },
                            {
                                icon: "󰐥",
                                label: "Shutdown",
                                action: "poweroff"
                            }
                        ]

                        Rectangle {
                            required property var modelData

                            Layout.fillHeight: true
                            Layout.fillWidth: true
                            radius: 5
                            color: actionButtonMA.containsMouse ? Qt.darker(Theme.base3, 1.2) : Theme.base3
                            Column {
                                anchors.centerIn: parent

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.bold: true
                                    font.pixelSize: 20
                                    color: Theme.text
                                    text: modelData.icon
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 14
                                    color: Theme.text
                                    text: modelData.label
                                }
                            }
                            MouseArea {
                                id: actionButtonMA
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: root.sessionService[modelData.action]()
                            }
                        }
                    }
                }
            }

            Rectangle { // mode
                Layout.preferredHeight: 50
                Layout.fillWidth: true
                Layout.leftMargin: 25
                Layout.rightMargin: 25

                color: Theme.base3
                radius: 5

                Rectangle {
                    width: profileButton.width
                    radius: 5
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    color: Theme.primary
                    x: root.currentIndex * (profileButton.width)

                    Behavior on x {
                        NumberAnimation {
                            duration: 400
                            easing.type: Easing.OutBack
                        }
                    }

                }

                RowLayout {
                    id: powerMode
                    anchors.fill: parent

                    Repeater {
                        id: profileSwitcher

                        model: root.profiles

                        Rectangle {
                            id: profileButton
                            required property var modelData

                            Layout.preferredHeight: 50
                            Layout.fillWidth: true
                            radius: 25
                            color: "transparent"

                            Behavior on color {
                                ColorAnimation {
                                    duration: 400
                                }
                            }

                            Text {
                                anchors.centerIn: parent
                                font.family: "JetBrainsMono Nerd Font"
                                font.bold: true
                                font.pixelSize: 14
                                color: Theme.text
                                text: modelData.label
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    root.batteryService.setPowerProfile(modelData.name);
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
