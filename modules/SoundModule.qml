import QtQuick
import QtQuick.Layouts

import Quickshell

import "../services"
import "../components"

IconButton {
    id: root
    required property AudioService audioService

    readonly property string volumeIcon: root.audioService.muted ? "󰝟" : "󰕾"

    value: root.audioService.ready
        ? `${root.volumeIcon} ${Math.round(root.audioService.volume * 100)}%`
        : "N/A"
}
