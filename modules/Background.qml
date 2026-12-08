import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../state"
import "../theme"

PanelWindow {
    id: root

    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "qs-background"
    color: Tokens.bg

    FileView {
        id: wallpaperFile
        path: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/qshybrid/wallpaper"
        watchChanges: true

        function syncPath() {
            const raw = text().trim()
            if (!raw) {
                ShellState.wallpaperPath = ""
                return
            }
            ShellState.wallpaperPath = raw.startsWith("/") ? ("file://" + raw) : raw
        }

        onLoaded: syncPath()
        onFileChanged: reload()
    }

    Image {
        anchors.fill: parent
        source: ShellState.wallpaperPath
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        visible: ShellState.wallpaperPath !== "" && status === Image.Ready
    }
}
