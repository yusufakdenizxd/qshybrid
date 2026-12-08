import QtQuick
import Quickshell.Io
import "../state"
import "../services"

SearchSelectPopup {
    id: root

    property var apps: []

    open: ShellState.launcherOpen
    title: "Apps"
    searchPlaceholder: "Launch app..."
    emptyText: "No apps found"
    items: apps

    onOpenChanged: {
        if (open && apps.length === 0) scanApps()
    }
    onSelected: value => SwayService.exec(value)
    onClosed: ShellState.launcherOpen = false

    function scanApps() {
        const script =
            "IFS=:; for base in \"${XDG_DATA_HOME:-$HOME/.local/share}\" ${XDG_DATA_DIRS:-/usr/local/share:/usr/share}; do " +
            "  d=\"$base/applications\"; " +
            "  [ -d \"$d\" ] || continue; " +
            "  find -L \"$d\" -maxdepth 2 -name '*.desktop' 2>/dev/null; " +
            "done | while IFS= read -r f; do " +
            "  awk '" +
            "/^\\[Desktop Entry\\]/ { in_entry=1; next } " +
            "/^\\[/ { in_entry=0; next } " +
            "in_entry && /^NoDisplay=true/ { nodisp=1 } " +
            "in_entry && /^Hidden=true/ { nodisp=1 } " +
            "in_entry && /^Terminal=true/ { nodisp=1 } " +
            "in_entry && /^Name=/ && name==\"\" { sub(/^Name=/, \"\"); name=$0 } " +
            "in_entry && /^Exec=/ && exec==\"\" { sub(/^Exec=/, \"\"); gsub(/ %[fFuUdDnNickvm]/, \"\"); exec=$0 } " +
            "END { if (name != \"\" && exec != \"\" && !nodisp) print name \"\\t\" exec }' \"$f\"; " +
            "done | LC_ALL=C sort -fu"
        scanProc.command = ["sh", "-c", script]
        scanProc.running = true
    }

    IpcHandler {
        target: "launcher"
        function toggle() {
            ShellState.launcherOpen = !ShellState.launcherOpen
        }
    }

    Process {
        id: scanProc
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n").filter(l => l.indexOf("\t") !== -1)
                root.apps = lines.map(l => {
                    const idx = l.indexOf("\t")
                    return {
                        label: l.slice(0, idx),
                        value: l.slice(idx + 1)
                    }
                })
            }
        }
    }
}
