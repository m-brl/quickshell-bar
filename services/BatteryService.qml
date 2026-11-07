import QtQuick

import Quickshell
import Quickshell.Io

import "../constants"

Item {
    id: root

    property int refreshInterval: 1000
    // tlpctl is a python script (~0.1s CPU per call): the profile is re-read on
    // start, after a switch and on charger plug/unplug, plus this slow fallback.
    property int profileRefreshInterval: 30000

    property string batteryPath: "/sys/class/power_supply/BAT0"
    property string acPath: "/sys/class/power_supply/AC"

    // Profil TLP (tlp-pd)
    property string profile: ""
    property string pendingProfile: ""
    property string shownProfile: pendingProfile !== "" ? pendingProfile : profile

    // Batterie : mêmes valeurs sysfs que `tlp-stat -b` (qui exige root)
    property bool available: false
    property string state: "Unknown"   // Charging, Discharging, Full, Not charging, Unknown
    readonly property bool charging: state === "Charging"
    property bool onAc: false
    property real percentage: 0        // 0..1
    property real energy: 0            // Wh
    property real energyFull: 0        // Wh
    property real energyFullDesign: 0  // Wh
    property real energyRate: 0        // W
    property int chargeCycles: 0
    readonly property real health: energyFullDesign > 0 ? energyFull / energyFullDesign : 0
    readonly property int timeToEmpty: state === "Discharging" && energyRate > 0
        ? Math.round(energy / energyRate * 3600) : 0
    readonly property int timeToFull: charging && energyRate > 0
        ? Math.round(Math.max(energyFull - energy, 0) / energyRate * 3600) : 0

    property int fanSpeed: 0
    property int fanLevel: 0

    // Consommation CPU (RAPL)
    property real cpuPower: 0
    property var powerHistory: []
    property int powerHistoryLength: 60
    property real lastEnergy: -1
    property real lastEnergyTime: 0
    property real maxEnergyRange: 0

    // tlp-pd bascule de profil sur les événements chargeur
    onOnAcChanged: profileDelayTimer.restart()

    Timer {
        id: refreshTimer
        interval: root.refreshInterval
        running: true
        repeat: true
        onTriggered: {
            batteryFile.reload()
            acFile.reload()
            fanFile.reload()
            cpuEnergyFile.reload()
        }
    }

    Timer {
        id: profileTimer
        interval: root.profileRefreshInterval
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refreshProfile()
    }

    Timer {
        id: profileDelayTimer
        interval: 2000
        onTriggered: root.refreshProfile()
    }

    function refreshProfile() {
        if (!tlpSet.running) tlpGet.running = true
    }

    function setPowerProfile(profile) {
        if (tlpSet.running) return
        root.pendingProfile = profile
        tlpSet.profile = profile
        tlpSet.running = true
    }

    function parseUevent(text) {
        var props = {}
        var lines = text.split("\n")
        for (var i = 0; i < lines.length; i++) {
            var eq = lines[i].indexOf("=")
            if (eq > 0) props[lines[i].substring(0, eq)] = lines[i].substring(eq + 1).trim()
        }
        return props
    }

    Process {
        id: tlpSet
        property string profile: ""
        command: [Executables.tlpctl, "set", profile]
        onExited: (exitCode) => {
            if (exitCode === 0) {
                root.profile = root.pendingProfile
            }
            root.pendingProfile = ""
            tlpGet.running = true
        }
    }

    Process {
        id: tlpGet
        command: [Executables.tlpctl, "get"]
        stdout: StdioCollector {
            onStreamFinished: {
                var profile = text.trim()
                if (profile !== "") root.profile = profile
            }
        }
    }

    FileView {
        id: batteryFile
        path: root.batteryPath + "/uevent"
        onLoaded: {
            var props = root.parseUevent(text())
            root.available = props.POWER_SUPPLY_PRESENT === "1"
            root.state = props.POWER_SUPPLY_STATUS || "Unknown"
            root.percentage = (parseInt(props.POWER_SUPPLY_CAPACITY, 10) || 0) / 100
            root.chargeCycles = parseInt(props.POWER_SUPPLY_CYCLE_COUNT, 10) || 0

            // µWh / µW, ou µAh / µA × µV sur les batteries qui exposent la charge
            var volts = (parseFloat(props.POWER_SUPPLY_VOLTAGE_NOW) || 0) / 1e6
            var wh = key => props["POWER_SUPPLY_ENERGY_" + key] !== undefined
                ? parseFloat(props["POWER_SUPPLY_ENERGY_" + key]) / 1e6
                : (parseFloat(props["POWER_SUPPLY_CHARGE_" + key]) || 0) / 1e6 * volts
            root.energy = wh("NOW")
            root.energyFull = wh("FULL")
            root.energyFullDesign = wh("FULL_DESIGN")
            root.energyRate = props.POWER_SUPPLY_POWER_NOW !== undefined
                ? Math.abs(parseFloat(props.POWER_SUPPLY_POWER_NOW)) / 1e6
                : Math.abs(parseFloat(props.POWER_SUPPLY_CURRENT_NOW) || 0) / 1e6 * volts
        }
        onLoadFailed: root.available = false
    }

    FileView {
        id: acFile
        path: root.acPath + "/online"
        onLoaded: root.onAc = text().trim() === "1"
    }

    FileView {
        id: fanFile
        path: "/proc/acpi/ibm/fan"
        onLoaded: {
            var lines = text().split("\n")
            var field = name => {
                var line = lines.find(line => line.startsWith(name))
                return line ? line.split(":")[1].trim() : ""
            }
            root.fanSpeed = parseInt(field("speed"), 10) || 0
            root.fanLevel = parseInt(field("level"), 10) || 0
        }
    }

    FileView {
        id: cpuEnergyRangeFile
        path: "/sys/class/powercap/intel-rapl:0/max_energy_range_uj"
        onLoaded: root.maxEnergyRange = parseFloat(text()) || 0
    }

    FileView {
        id: cpuEnergyFile
        path: "/sys/class/powercap/intel-rapl:0/energy_uj"
        onLoaded: {
            var energy = parseFloat(text())
            if (isNaN(energy)) return   // fichier illisible (permissions ?)
            var now = Date.now()

            if (root.lastEnergy >= 0) {
                var delta = energy - root.lastEnergy
                if (delta < 0) delta += root.maxEnergyRange   // compteur qui boucle
                var dt = (now - root.lastEnergyTime) * 1000    // ms → µs
                if (dt > 0) {
                    root.cpuPower = delta / dt
                    var history = root.powerHistory.concat([root.cpuPower])
                    if (history.length > root.powerHistoryLength)
                    history = history.slice(-root.powerHistoryLength)
                    root.powerHistory = history
                }
            }
            root.lastEnergy = energy
            root.lastEnergyTime = now
        }
    }
}
