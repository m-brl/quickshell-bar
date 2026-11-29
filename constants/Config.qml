pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var values: ({})

    readonly property string palettePath: resolvePath(get("palette_path", "theme.json"))

    function get(key: string, fallback: string): string {
        return values[key] !== undefined ? values[key] : fallback;
    }

    function parse(content: string): var {
        const result = {};
        for (const raw of content.split("\n")) {
            const line = raw.trim();
            if (line === "" || line.startsWith("#") || line.startsWith(";"))
                continue;
            const eq = line.indexOf("=");
            if (eq < 0) {
                console.warn(`config.cfg: ignoring malformed line: ${line}`);
                continue;
            }
            let value = line.slice(eq + 1).trim();
            if (value.length >= 2 && (value[0] === '"' || value[0] === "'") && value.endsWith(value[0]))
                value = value.slice(1, -1);
            result[line.slice(0, eq).trim()] = value;
        }
        return result;
    }

    function resolvePath(p: string): string {
        if (p.startsWith("~/"))
            return Quickshell.env("HOME") + p.slice(1);
        if (p.startsWith("/"))
            return p;
        return Quickshell.shellPath(p);
    }

    FileView {
        path: Quickshell.shellPath("config.cfg")
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.values = root.parse(text())
        onLoadFailed: root.values = {}
    }
}
