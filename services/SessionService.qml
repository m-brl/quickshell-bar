import QtQuick

import Quickshell

import "../constants"

Item {
    id: root

    function lock() { Quickshell.execDetached([Executables.loginctl, "lock-session"]) }
    function suspend() { Quickshell.execDetached([Executables.systemctl, "suspend"]) }
    function reboot() { Quickshell.execDetached([Executables.systemctl, "reboot"]) }
    function poweroff() { Quickshell.execDetached([Executables.systemctl, "poweroff"]) }
}
