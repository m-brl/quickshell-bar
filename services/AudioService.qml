import QtQuick

import Quickshell
import Quickshell.Io

import "../constants"

Item {
    id: root

    // Streams are also refreshed on `pactl subscribe` events, so this is only
    // a resync fallback.
    property int refreshInterval: 1000

    property bool ready: false
    property bool isMicInUse: false
    property real volume: 0
    property bool muted: false
    property var activeSourceOutputs: []
    property var activeSinkInputs: []

    // Default sink volume/mute changed (not emitted for the initial fetch)
    signal sinkUpdated()

    function refresh() {
        fetchSourceOutputsProcess.running = true;
        fetchSinkInputsProcess.running = true;
    }

    function toggleSourceMute(index) {
        proc.command = [Executables.pactl, "set-source-output-mute", index, "toggle"];
        proc.running = true;
    }

    function toggleSinkMute(index) {
        proc.command = [Executables.pactl, "set-sink-input-mute", index, "toggle"];
        proc.running = true;
    }

    function openMixer() {
        Quickshell.execDetached([Executables.pavucontrol]);
    }

    Process {
        id: subscribeProcess
        command: [Executables.pactl, "subscribe"]
        running: true
        stdout: SplitParser {
            onRead: line => {
                if (line.includes(" on sink #") || line.includes(" on server")) {
                    fetchVolumeProcess.running = true;
                } else if (line.includes(" on source-output #")) {
                    fetchSourceOutputsProcess.running = true;
                } else if (line.includes(" on sink-input #")) {
                    fetchSinkInputsProcess.running = true;
                }
            }
        }
        // pipewire-pulse restarted: resubscribe
        onExited: resubscribeTimer.start()
    }

    Timer {
        id: resubscribeTimer
        interval: 2000
        onTriggered: {
            subscribeProcess.running = true;
            fetchVolumeProcess.running = true;
        }
    }

    Process {
        id: fetchVolumeProcess
        command: [Executables.sh, "-c", `${Executables.pactl} get-sink-volume @DEFAULT_SINK@; ${Executables.pactl} get-sink-mute @DEFAULT_SINK@`]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                const volumeMatch = text.match(/Volume:.*?(\d+)%/);
                const muteMatch = text.match(/Mute:\s*(yes|no)/);

                if (volumeMatch && muteMatch) {
                    const volume = parseInt(volumeMatch[1]) / 100;
                    const muted = muteMatch[1] === "yes";
                    const changed = volume !== root.volume || muted !== root.muted;

                    root.volume = volume;
                    root.muted = muted;
                    if (root.ready && changed) root.sinkUpdated();
                    root.ready = true;
                }
            }
        }
    }

    Process {
        id: fetchSourceOutputsProcess
        command: [Executables.pactl, "--format=json", "list", "source-outputs"]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const raw = text.trim();
                    if (!raw) {
                        root.isMicInUse = false;
                        root.activeSourceOutputs = [];
                        return;
                    }

                    const data = JSON.parse(raw);
                    const activeStreams = data.filter(item => !item.corked);

                    root.isMicInUse = activeStreams.length > 0;

                    root.activeSourceOutputs = activeStreams.map(item => ({
                        index: item.index,
                        name: item.properties && item.properties["application.name"] || "Unknown",
                        mute: item.mute,
                    }))
                } catch (e) {
                    root.isMicInUse = false;
                }
            }
        }
    }


    Process {
        id: fetchSinkInputsProcess
        command: [Executables.pactl, "--format=json", "list", "sink-inputs"]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const raw = text.trim();
                    if (!raw) {
                        root.activeSinkInputs = [];
                        return;
                    }

                    const data = JSON.parse(raw);
                    const activeStreams = data.filter(item => !item.corked);


                    root.activeSinkInputs = activeStreams.map(item => ({
                        index: item.index,
                        name: item.properties && item.properties["application.name"] || "Unknown",
                        mute: item.mute,
                    }))
                } catch (e) {
                    root.activeSinkInputs = [];
                }
            }
        }
    }

    Timer {
        id: refreshTimer
        interval: root.refreshInterval
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Process {
        id: proc

        onExited: root.refresh()
    }
}
