import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../state"
import "../theme"
import "../services"

PanelWindow {
    id: root
    property bool moveMode: false

    function stepWorkspace(delta) {
        if (root.moveMode) {
            const curWs = ShellState.workspaces.find(w => w.focused)
            const curNum = curWs ? curWs.num : 1
            const target = Math.max(1, curNum + delta)
            SwayService.exec("swaymsg \"move container to workspace number " + target + "; workspace number " + target + "\"")
        } else {
            SwayService.exec("swaymsg workspace " + (delta < 0 ? "prev" : "next"))
        }
    }

    visible: ShellState.tabletMode
    anchors { left: true; top: true; bottom: true }
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "qs-tablet-bar"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    implicitWidth: Tokens.touchTarget + 8
    color: "transparent"

    Rectangle {
        anchors.fill: parent
        color: Tokens.bg

        ColumnLayout {
            id: col
            anchors {
                fill: parent
                leftMargin: 4
                rightMargin: 4
                topMargin: Tokens.gap
                bottomMargin: Tokens.gap
            }
            spacing: Tokens.gap

            Item { Layout.fillHeight: true }

            component ToolBtn: Rectangle {
                property string icon: ""
                property bool active: false
                signal triggered()

                Layout.fillWidth: true
                implicitHeight: Tokens.touchTarget * 2
                color: (btnMouse.pressed || active) ? Tokens.accent : Tokens.surface
                radius: Tokens.radius * 1.5

                Text {
                    anchors.centerIn: parent
                    text: parent.icon
                    color: (btnMouse.pressed || parent.active) ? Tokens.bg : Tokens.fg
                    font.family: Tokens.fontFamily
                    font.pixelSize: Tokens.fontSize + 6
                }
                MouseArea {
                    id: btnMouse
                    anchors.fill: parent
                    onClicked: parent.triggered()
                }
            }

            ToolBtn {
                icon: "󰀻"
                onTriggered: SwayService.launchApp()
            }

            ToolBtn {
                icon: "󰁁"
                active: root.moveMode
                onTriggered: root.moveMode = !root.moveMode
            }

            ToolBtn {
                icon: "󰁍"
                onTriggered: root.stepWorkspace(-1)
            }

            ToolBtn {
                icon: "󰁔"
                onTriggered: root.stepWorkspace(1)
            }

            ToolBtn {
                icon: "󰹑"
                onTriggered: ShellState.screenshotOpen = true
            }

            ToolBtn {
                icon: "󰆏"
                onTriggered: SystemService.exec("wtype -M ctrl c -m ctrl")
            }

            ToolBtn {
                icon: "󰆒"
                onTriggered: SystemService.exec("wtype -M ctrl v -m ctrl")
            }

            ToolBtn {
                icon: "󰎞"
                onTriggered: SwayService.exec("swaymsg exec -- nu --config \"$HOME/.config/nushell/config.nu\" -c 'daily-note'")
            }

            ToolBtn {
                icon: "󰌌"
                active: ShellState.oskVisible
                onTriggered: ShellState.oskVisible = !ShellState.oskVisible
            }

            Item { Layout.fillHeight: true }
        }
    }
}
