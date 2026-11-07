pragma Singleton
import QtQuick

// Every external executable the bar runs. Services build their commands from
// these, so a binary missing from the quickshell-bar service PATH can be
// pinned to an absolute path here.
QtObject {
    readonly property string sh: "sh"

    // audio
    readonly property string pactl: "pactl"
    readonly property string pavucontrol: "pavucontrol"

    // power
    readonly property string tlpctl: "tlpctl"
    readonly property string loginctl: "loginctl"
    readonly property string systemctl: "systemctl"

    // messages
    readonly property string notmuch: "notmuch"
    readonly property string nc: "nc"

    // clipboard
    readonly property string cliphist: "cliphist"
    readonly property string wlCopy: "wl-copy"
    readonly property string xdgOpen: "xdg-open"

    // bluetooth
    readonly property string bluemanManager: "blueman-manager"
}
