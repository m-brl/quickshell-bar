import QtQuick

import Quickshell.Io

import "../constants"

Item {
    id: root

    property int refreshInterval: 1000
    // History is only polled while something displays it (the clipboard window)
    property bool watching: false

    property string dbPath: "~/.cache/cliphist/db"
    property var clipboardHistory: []

    function getFilteredHistory(searchTerm) {
        if (!searchTerm) return root.clipboardHistory;

        let re;
        try {
            re = new RegExp(searchTerm, "i");
        } catch (e) {
            return [];
        }
        return root.clipboardHistory.filter(item => re.test(item.content));
    }

    Process {
        id: fetchClipboardProcess
        command: [Executables.cliphist, "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const raw = text.trim();
                    if (!raw) {
                        root.clipboardHistory = [];
                        return;
                    }

                    const data = raw
                        .split("\n")
                        .filter(item => item.length > 0)
                        .map(item => {
                            const tab = item.indexOf("\t")
                            return {
                                id: item.substring(0, tab),
                                content: item.substring(tab + 1)
                            }
                        })
                    root.clipboardHistory = data;
                } catch (e) {
                    console.error("Error parsing clipboard history:", e);
                }
            }
        }
    }

    Timer {
        id: refreshTimer
        interval: root.refreshInterval
        running: root.watching
        repeat: true
        onTriggered: {
            root.fetchClipboardHistory()
        }
    }

    function fetchClipboardHistory() {
        fetchClipboardProcess.running = true;
    }

    Process {
        id: copyProcess
        property int itemId: -1

        command: [Executables.sh, "-c", `${Executables.cliphist} decode ${copyProcess.itemId} | ${Executables.wlCopy}`]
    }

    function copyToClipboard(item) {
        copyProcess.itemId = item.id;
        copyProcess.running = true;
    }


    Process {
        id: dumpProcess
        property int itemId: -1

        command: [Executables.sh, "-c", `${Executables.cliphist} decode ${dumpProcess.itemId} > /tmp/cliphist_dump_${dumpProcess.itemId}.txt`]
    }

    function dumpToFile(item) {
        dumpProcess.itemId = item.id;
        dumpProcess.running = true;
    }

    Process {
        id: editorProcess
        property int itemId: -1

        command: [Executables.sh, "-c", `${Executables.cliphist} decode ${editorProcess.itemId} > /tmp/cliphist_dump_${editorProcess.itemId}.txt && ${Executables.xdgOpen} /tmp/cliphist_dump_${editorProcess.itemId}.txt`]
    }

    function openInEditor(item) {
        editorProcess.itemId = item.id;
        editorProcess.running = true;
    }

    Process {
        id: clearHistory
        command: [Executables.cliphist, "wipe"]
        onExited: root.fetchClipboardHistory()
    }

    function clearClipboardHistory() {
        clearHistory.running = true;
    }
}
