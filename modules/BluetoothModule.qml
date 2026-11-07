import QtQuick
import QtQuick.Layouts

import Quickshell

import "../services"
import "../components"

IconButton {
    id: root
    required property BluetoothService bluetoothService

    readonly property string bluetoothIcon: {
        if (!root.bluetoothService.enabled) return "󰂲"
        if (!root.bluetoothService.connected) return "󰂯"
        return "󰂱"
    }

    value: root.bluetoothIcon
}
