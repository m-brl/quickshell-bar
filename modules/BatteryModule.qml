import QtQuick
import QtQuick.Layouts

import Quickshell

import "../services"
import "../components"

IconButton {
    id: root

    required property BatteryService batteryService

    readonly property real percentage: root.batteryService.percentage

    property string batteryIcon: {
        if (root.batteryService.charging) return "󰂄"

        if (root.percentage >= 1.0) return "󰁹"
        if (root.percentage >= 0.9) return "󰂂"
        if (root.percentage >= 0.8) return "󰂁"
        if (root.percentage >= 0.7) return "󰂀"
        if (root.percentage >= 0.6) return "󰁿"
        if (root.percentage >= 0.5) return "󰁾"
        if (root.percentage >= 0.4) return "󰁽"
        if (root.percentage >= 0.3) return "󰁼"
        if (root.percentage >= 0.2) return "󰁻"
        return "󰁺"
    }

    value: root.batteryService.available
        ? `${root.batteryIcon} ${Math.round(root.percentage * 100)}%`
        : "N/A"
}
