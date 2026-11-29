pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    readonly property color base00: "#" + palette.base00
    readonly property color base01: "#" + palette.base01
    readonly property color base02: "#" + palette.base02
    readonly property color base03: "#" + palette.base03
    readonly property color base04: "#" + palette.base04
    readonly property color base05: "#" + palette.base05
    readonly property color base06: "#" + palette.base06
    readonly property color base07: "#" + palette.base07
    readonly property color base08: "#" + palette.base08
    readonly property color base09: "#" + palette.base09
    readonly property color base0A: "#" + palette.base0A
    readonly property color base0B: "#" + palette.base0B
    readonly property color base0C: "#" + palette.base0C
    readonly property color base0D: "#" + palette.base0D
    readonly property color base0E: "#" + palette.base0E
    readonly property color base0F: "#" + palette.base0F

    readonly property color text: base05

    readonly property color primary: base0F
    readonly property color primary1: base0D
    readonly property color primary2: base0C

    readonly property color red: base08
    readonly property color orange: base09
    readonly property color yellow: base0A
    readonly property color green: base0B
    readonly property color purple: base0E

    readonly property color base0: base00
    readonly property color base1: base01
    readonly property color base2: base02
    readonly property color base3: base03

    readonly property string fontFamily: "JetBrainsMono Nerd Font"

    FileView {
        path: Quickshell.shellPath("theme.json")
        watchChanges: true
        onFileChanged: reload()

        JsonAdapter {
            id: palette
            property string base00: "2e3440"
            property string base01: "3b4252"
            property string base02: "434c5e"
            property string base03: "4c566a"
            property string base04: "d8dee9"
            property string base05: "e5e9f0"
            property string base06: "eceff4"
            property string base07: "8fbcbb"
            property string base08: "bf616a"
            property string base09: "d08770"
            property string base0A: "ebcb8b"
            property string base0B: "a3be8c"
            property string base0C: "88c0d0"
            property string base0D: "81a1c1"
            property string base0E: "b48ead"
            property string base0F: "5e81ac"
        }
    }
}
