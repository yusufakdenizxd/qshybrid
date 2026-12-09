pragma Singleton
import QtQuick
import Quickshell.Io
import "../state"

Item {
    id: root

    property var canvasApps: ["krita", "com.github.flxzt.rnote", "xournalpp"]
    property bool _wsDirty: false
    property bool _treeDirty: false

    function refresh() {
        refreshWorkspaces()
        refreshTree()
    }

    function refreshWorkspaces() {
        if (wsProc.running) {
            _wsDirty = true
        } else {
            _wsDirty = false
            wsProc.running = true
        }
    }

    function refreshTree() {
        if (treeProc.running) {
            _treeDirty = true
        } else {
            _treeDirty = false
            treeProc.running = true
        }
    }

    function focusWorkspace(ws) {
        if (typeof ws === "string") {
            exec("swaymsg workspace \"" + ws.replace(/"/g, "\\\"") + "\"")
        } else {
            exec("swaymsg workspace number " + ws)
        }
    }

    function launchApp() {
        ShellState.launcherOpen = !ShellState.launcherOpen
    }

    function setTransform(mode) {
        if (mode !== "normal" && mode !== "180") return
        if (!ShellState.tabletMode && mode !== "normal") return
        if (ShellState.rotationLocked && mode !== "normal") return
        exec("swaymsg output '*' transform " + mode)
    }

    function exec(cmd) {
        console.log("[SwayService.exec]", cmd)
        runner.command = ["sh", "-c", cmd]
        runner.running = true
    }

    Process {
        id: runner
        stderr: SplitParser {
            onRead: data => console.warn("[SwayService.stderr]", data)
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                console.warn("[SwayService.exit]", exitCode, exitStatus)
            }
        }
    }

    Process {
        id: wsProc
        command: ["swaymsg", "-t", "get_workspaces", "-r"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const list = JSON.parse(text)
                    ShellState.workspaces = list.map(w => ({
                        num: w.num,
                        name: w.name,
                        focused: w.focused
                    }))
                } catch (e) {}
            }
        }
        onExited: {
            if (root._wsDirty) root.refreshWorkspaces()
        }
    }

    Process {
        id: treeProc
        command: ["swaymsg", "-t", "get_tree", "-r"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const rootNode = JSON.parse(text)
                    root.applyFocusedNode(root.findFocused(rootNode))
                } catch (e) {}
            }
        }
        onExited: {
            if (root._treeDirty) root.refreshTree()
        }
    }

    Process {
        id: subscribeProc
        command: ["swaymsg", "-r", "-m", "-t", "subscribe", "[\"workspace\",\"window\"]"]
        running: true
        stdout: SplitParser {
            onRead: data => {
                const line = data.trim()
                if (!line) return
                try {
                    root.handleSwayEvent(JSON.parse(line))
                } catch (e) {}
            }
        }
        onExited: restartTimer.restart()
    }

    Timer {
        id: restartTimer
        interval: 1000
        repeat: false
        onTriggered: {
            subscribeProc.running = true
            root.refresh()
        }
    }

    function applyFocusedNode(node) {
        if (!node) return
        const app = (node.app_id || (node.window_properties && node.window_properties.class) || "").toLowerCase()
        ShellState.activeApp = app
        ShellState.activeTitle = node.name || ""
    }

    function handleSwayEvent(ev) {
        if (!ev || !ev.change) return

        if (ev.container) {
            if (ev.change === "focus" || (ev.change === "title" && ev.container.focused)) {
                applyFocusedNode(ev.container)
            } else if (ev.change === "close" || ev.change === "move") {
                refreshTree()
            }
            return
        }

        if (ev.change === "focus") {
            ShellState.panelOpen = false
            ShellState.calendarOpen = false
            ShellState.themePopupOpen = false
            ShellState.wallpaperPopupOpen = false
            ShellState.launcherOpen = false
            ShellState.wifiPopupOpen = false
            ShellState.btPopupOpen = false
        }

        if (ev.change === "focus" && ev.current && ShellState.workspaces.some(w => w.num === ev.current.num)) {
            ShellState.workspaces = ShellState.workspaces.map(w => ({
                num: w.num,
                name: w.name,
                focused: w.num === ev.current.num
            }))
        }

        refreshWorkspaces()
        if (ev.change === "focus" || ev.change === "init" || ev.change === "empty" || ev.change === "move") {
            refreshTree()
        }
    }

    function findFocused(node) {
        if (node.focused) return node
        const kids = (node.nodes || []).concat(node.floating_nodes || [])
        for (let i = 0; i < kids.length; i++) {
            const hit = findFocused(kids[i])
            if (hit) return hit
        }
        return null
    }

    Component.onCompleted: refresh()
}
