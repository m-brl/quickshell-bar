import QtQuick

import Quickshell.Io

import "../constants"

Item {
    id: root

    property int refreshInterval: 1000

    property int nbEmail: 0
    property int nbWhatsapp: 0

    Process {
        id: mailProcess
        command: [Executables.notmuch, "count", "tag:unread"]

        stdout: SplitParser {
            onRead: data => {
                root.nbEmail = parseInt(data.trim(), 10) || 0
            }
        }
    }


    Process {
        id: whatsappProcess
        command: [Executables.sh, "-c", `echo | ${Executables.nc} -U -N "$XDG_RUNTIME_DIR/whatsapp-unreadd.sock"`]

        stdout: StdioCollector {
            onStreamFinished:  {
                let data = text.trim()
                root.nbWhatsapp = parseInt(data.trim(), 10) || 0
            }
        }
    }

    Timer {
        id: refreshTimer
        interval: root.refreshInterval
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            mailProcess.running = true;
            whatsappProcess.running = true;
        }
    }
}
