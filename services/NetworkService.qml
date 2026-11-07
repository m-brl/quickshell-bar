import QtQuick

import Quickshell
import Quickshell.Networking

// Event-driven (NetworkManager over D-Bus): no refresh timer needed.
Item {
    id: root

    // Wi-Fi scanning is costly: only enable it while a network list is shown
    property bool scanning: false

    readonly property var devices: Networking.devices.values
    readonly property var device: root.devices.find(d => d.connected && d.type === DeviceType.Wired)
        || root.devices.find(d => d.connected)
        || null
    readonly property var network: root.device
        ? root.device.networks.values.find(n => n.connected) || null
        : null

    readonly property bool connected: root.device !== null
    readonly property bool wired: root.connected && root.device.type === DeviceType.Wired
    readonly property bool wifi: root.connected && root.device.type === DeviceType.Wifi
    // 0..100, -1 when not on Wi-Fi
    readonly property int signalStrength: {
        if (!root.wifi || !root.network) return -1
        const strength = root.network.signalStrength
        return Math.round(strength <= 1 ? strength * 100 : strength)
    }

    function updateScanning() {
        for (const d of root.devices) {
            if (d.type === DeviceType.Wifi) d.scannerEnabled = root.scanning
        }
    }

    onScanningChanged: root.updateScanning()
    onDevicesChanged: if (root.scanning) root.updateScanning()
}
