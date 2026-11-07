import QtQuick
import QtQuick.Layouts

import Quickshell

import "../services"
import "../components"

IconButton {
    id: root
    required property NetworkService networkService

    readonly property string networkIcon: {
        if (root.networkService.wired) return "󰈀"
        if (root.networkService.wifi) {
            const strength = root.networkService.signalStrength
            if (strength >= 75) return "󰤨"
            if (strength >= 50) return "󰤥"
            if (strength >= 25) return "󰤢"
            if (strength >= 0) return "󰤟"
        }
        return "N/A"
    }

    value: root.networkIcon
}
