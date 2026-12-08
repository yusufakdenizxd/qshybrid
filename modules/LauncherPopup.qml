import QtQuick
import Quickshell.Io
import "../state"
import "../services"

SearchSelectPopup {
    id: root

    property var apps: []
    property bool appsLoaded: false

    open: ShellState.launcherOpen && appsLoaded
    title: "Apps"
    searchPlaceholder: "Launch app..."
    emptyText: "No apps found"
    items: apps

    Component.onCompleted: scanApps()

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
            "in_entry && /^Icon=/ && icon==\"\" { sub(/^Icon=/, \"\"); icon=$0 } " +
            "in_entry && /^Comment=/ && desc==\"\" { sub(/^Comment=/, \"\"); desc=$0 } " +
            "in_entry && /^GenericName=/ && gname==\"\" { sub(/^GenericName=/, \"\"); gname=$0 } " +
            "END { if (name != \"\" && exec != \"\" && !nodisp) print name \"\\t\" exec \"\\t\" icon \"\\t\" (desc != \"\" ? desc : gname) }' \"$f\"; " +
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
                    const parts = l.split("\t")
                    return {
                        label: parts[0],
                        value: parts[1],
                        icon: parts[2] || "",
                        description: parts[3] || ""
                    }
                })
                root.appsLoaded = true
            }
        }
    }
}
