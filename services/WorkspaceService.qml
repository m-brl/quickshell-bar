import QtQuick

import Quickshell
import Quickshell.Hyprland

// Event-driven (Hyprland IPC socket): no refresh timer needed.
Item {
    id: root

    readonly property var workspaces: Hyprland.workspaces

    function activate(workspace) {
        workspace.activate()
    }
}
