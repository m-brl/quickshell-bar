import QtQuick

import Quickshell
import Quickshell.Services.Mpris

Item {
    id: root

    // MPRIS doesn't push position updates: re-read it while playing
    property int refreshInterval: 1000

    readonly property var player: Mpris.players.values.length > 0 ? Mpris.players.values[0] : null
    readonly property bool available: root.player !== null

    readonly property bool isPlaying: root.available && root.player.isPlaying
    readonly property string title: root.available ? root.player.trackTitle : ""
    readonly property string artists: root.available ? root.player.trackArtists : ""
    readonly property string artUrl: root.available ? root.player.trackArtUrl : ""
    readonly property real position: root.available ? root.player.position : 0
    readonly property real length: root.available ? root.player.length : 0

    readonly property bool canGoPrevious: root.available && root.player.canGoPrevious
    readonly property bool canGoNext: root.available && root.player.canGoNext
    readonly property bool canTogglePlaying: root.available && root.player.canTogglePlaying

    function previous() { if (root.available) root.player.previous() }
    function next() { if (root.available) root.player.next() }
    function togglePlaying() { if (root.available) root.player.togglePlaying() }
    function raise() { if (root.available) root.player.raise() }

    Timer {
        id: refreshTimer
        interval: root.refreshInterval
        running: root.isPlaying
        repeat: true
        onTriggered: root.player.positionChanged()
    }
}
