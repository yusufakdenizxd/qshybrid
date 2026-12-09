import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../state"
import "../theme"

PanelWindow {
    id: root

    visible: ShellState.screenshotOpen
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs-screenshot"
    WlrLayershell.keyboardFocus: ShellState.screenshotOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    color: "transparent"

    property bool dragging: false
    property real startX: 0
    property real startY: 0
    property real curX: 0
    property real curY: 0

    readonly property int selX: Math.round(Math.min(startX, curX))
    readonly property int selY: Math.round(Math.min(startY, curY))
    readonly property int selW: Math.round(Math.abs(curX - startX))
    readonly property int selH: Math.round(Math.abs(curY - startY))

    Process {
        id: shotProc
        stderr: SplitParser {
            onRead: data => console.warn("[Screenshot.stderr]", data)
        }
    }

    onVisibleChanged: {
        if (visible) dragging = false
    }

    Item {
        anchors.fill: parent
        focus: ShellState.screenshotOpen
        Keys.onEscapePressed: ShellState.screenshotOpen = false

        Rectangle {
            anchors.fill: parent
            color: "#55000000"
        }

        Rectangle {
            visible: root.dragging && root.selW > 2 && root.selH > 2
            x: root.selX
            y: root.selY
            width: root.selW
            height: root.selH
            color: "#22ffffff"
            border.color: Tokens.accent
            border.width: 2
        }

        MouseArea {
            anchors.fill: parent
            onPressed: mouse => {
                root.startX = mouse.x
                root.startY = mouse.y
                root.curX = mouse.x
                root.curY = mouse.y
                root.dragging = true
            }
            onPositionChanged: mouse => {
                if (root.dragging) {
                    root.curX = Math.max(0, Math.min(root.width, mouse.x))
                    root.curY = Math.max(0, Math.min(root.height, mouse.y))
                }
            }
            onReleased: {
                if (!root.dragging) return
                root.dragging = false
                const x = root.selX
                const y = root.selY
                const w = root.selW
                const h = root.selH
                ShellState.screenshotOpen = false
                if (w >= 8 && h >= 8) {
                    const ox = root.screen ? root.screen.x : 0
                    const oy = root.screen ? root.screen.y : 0
                    const geom = (ox + x) + "," + (oy + y) + " " + w + "x" + h
                    shotProc.command = [
                        "sh", "-c",
                        "sleep 0.15 && grim -g '" + geom + "' - | wl-copy -t image/png && notify-send -u normal 'Ekran Görüntüsü' 'Seçilen alan panoya kopyalandı'"
                    ]
                    shotProc.running = true
                }
            }
        }
    }
}
