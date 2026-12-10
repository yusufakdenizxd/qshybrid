import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../state"
import "../theme"

PanelWindow {
    id: root

    visible: ShellState.oskVisible
    anchors { top: true; left: true }
    margins.left: Math.max(0, Math.round((screen ? screen.width : 1280) / 2 - implicitWidth / 2))
    margins.top: Math.max(0, Math.round((screen ? screen.height : 800) - implicitHeight - 24))
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "qs-osk"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    implicitWidth: 884
    implicitHeight: kbdCol.implicitHeight + Tokens.gap * 2
    color: "transparent"

    property bool shiftOn: false
    property bool ctrlOn: false
    property bool altOn: false

    Process { id: oskProc }

    function sendKey(keyName, isLiteral) {
        if (keyName === " ") {
            oskProc.command = ["sh", "-c", "if command -v ydotool >/dev/null 2>&1; then ydotool key 57:1 57:0; else wtype -- ' '; fi"]
            oskProc.running = true
            if (shiftOn) shiftOn = false
            if (ctrlOn) ctrlOn = false
            if (altOn) altOn = false
            return
        }
        let cmd = "wtype"
        if (ctrlOn) cmd += " -M ctrl"
        if (altOn) cmd += " -M alt"
        if (isLiteral) {
            const safe = keyName.replace(/'/g, "'\\''")
            cmd += " -- '" + safe + "'"
        } else {
            cmd += " -k " + keyName
        }
        if (altOn) cmd += " -m alt"
        if (ctrlOn) cmd += " -m ctrl"

        oskProc.command = ["sh", "-c", cmd]
        oskProc.running = true

        if (shiftOn) shiftOn = false
        if (ctrlOn) ctrlOn = false
        if (altOn) altOn = false
    }

    component KeyBtn: Rectangle {
        property string label: ""
        property string send: label
        property bool literal: true
        property bool active: false
        property real weight: 1
        signal customAction()
        property bool hasCustom: false

        Layout.fillWidth: true
        Layout.preferredWidth: weight * 52
        implicitHeight: Math.round((Tokens.touchTarget + 4) * 1.3)
        color: keyMouse.pressed || active ? Tokens.accent : Tokens.surface
        radius: Tokens.radius * 1.5

        Text {
            anchors.centerIn: parent
            text: parent.label
            color: keyMouse.pressed || parent.active ? Tokens.bg : Tokens.fg
            font.family: Tokens.fontFamily
            font.pixelSize: Tokens.fontSize + 4
            font.bold: parent.active
        }
        MouseArea {
            id: keyMouse
            anchors.fill: parent
            onClicked: {
                if (parent.hasCustom) parent.customAction()
                else root.sendKey(parent.send, parent.literal)
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Tokens.bg
        border.color: Tokens.border
        radius: Tokens.radius * 2

        ColumnLayout {
            id: kbdCol
            anchors {
                fill: parent
                margins: Tokens.gap
            }
            spacing: Tokens.gap

            Item {
                Layout.fillWidth: true
                implicitHeight: 16

                Rectangle {
                    anchors.centerIn: parent
                    width: 48
                    height: 4
                    radius: 2
                    color: dragMouse.pressed ? Tokens.accent : Tokens.fgMuted
                }

                MouseArea {
                    id: dragMouse
                    anchors.fill: parent
                    property real startX: 0
                    property real startY: 0
                    onPressed: mouse => {
                        startX = mouse.x
                        startY = mouse.y
                    }
                    onReleased: mouse => {
                        const maxX = Math.max(0, (root.screen ? root.screen.width : 1280) - root.implicitWidth)
                        const maxY = Math.max(0, (root.screen ? root.screen.height : 800) - root.implicitHeight)
                        root.margins.left = Math.max(0, Math.min(maxX, Math.round(root.margins.left + (mouse.x - startX))))
                        root.margins.top = Math.max(0, Math.min(maxY, Math.round(root.margins.top + (mouse.y - startY))))
                    }
                }
            }

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.gap
            Repeater {
                model: root.shiftOn
                    ? ["!", "@", "#", "$", "%", "^", "&", "*", "(", ")"]
                    : ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"]
                KeyBtn { required property string modelData; label: modelData }
            }
            KeyBtn { label: "⌫"; send: "BackSpace"; literal: false; weight: 1.4 }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.gap
            Repeater {
                model: ["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"]
                KeyBtn {
                    required property string modelData
                    label: root.shiftOn ? modelData.toUpperCase() : modelData
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.gap
            Repeater {
                model: ["a", "s", "d", "f", "g", "h", "j", "k", "l"]
                KeyBtn {
                    required property string modelData
                    label: root.shiftOn ? modelData.toUpperCase() : modelData
                }
            }
            KeyBtn { label: "⏎"; send: "Return"; literal: false; weight: 1.5 }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.gap
            KeyBtn {
                label: "⇧"
                active: root.shiftOn
                weight: 1.4
                hasCustom: true
                onCustomAction: root.shiftOn = !root.shiftOn
            }
            Repeater {
                model: ["z", "x", "c", "v", "b", "n", "m"]
                KeyBtn {
                    required property string modelData
                    label: root.shiftOn ? modelData.toUpperCase() : modelData
                }
            }
            KeyBtn { label: root.shiftOn ? "<" : "," }
            KeyBtn { label: root.shiftOn ? ">" : "." }
            KeyBtn { label: root.shiftOn ? "?" : "/" }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.gap
            KeyBtn {
                label: "Ctrl"
                active: root.ctrlOn
                weight: 1.3
                hasCustom: true
                onCustomAction: root.ctrlOn = !root.ctrlOn
            }
            KeyBtn {
                label: "Alt"
                active: root.altOn
                weight: 1.2
                hasCustom: true
                onCustomAction: root.altOn = !root.altOn
            }
            KeyBtn { label: "Tab"; send: "Tab"; literal: false; weight: 1.2 }
            KeyBtn { label: "Space"; send: " "; literal: true; weight: 4.0 }
            KeyBtn { label: "←"; send: "Left"; literal: false; weight: 1.1 }
            KeyBtn { label: "→"; send: "Right"; literal: false; weight: 1.1 }
            KeyBtn {
                label: "✕"
                weight: 1.2
                hasCustom: true
                onCustomAction: ShellState.oskVisible = false
            }
        }
        }
    }
}
