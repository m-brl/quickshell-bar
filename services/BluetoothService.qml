import QtQuick

import Quickshell
import Quickshell.Bluetooth

import "../constants"

// Event-driven (BlueZ over D-Bus): no refresh timer needed.
Item {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: root.adapter !== null
    readonly property bool enabled: root.available && root.adapter.enabled
    readonly property var connectedDevices: root.enabled
        ? root.adapter.devices.values.filter(d => d.connected)
        : []
    readonly property bool connected: root.connectedDevices.length > 0

    function openManager() {
        Quickshell.execDetached([Executables.bluemanManager])
    }
}
