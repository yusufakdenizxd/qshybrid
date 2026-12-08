import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "../state"
import "../theme"
import "../services"

SearchSelectPopup {
    id: root

    property var devices: []
    property string connectedMac: ""

    open: ShellState.btPopupOpen
    searchPlaceholder: "Search Bluetooth devices..."
    emptyText: ShellState.btEnabled ? "No paired devices found" : "Bluetooth is disabled"
    activeValue: connectedMac
    items: devices

    onOpenChanged: {
        if (open) scanBt()
    }

    onSelected: value => {
        if (value === connectedMac) {
            SystemService.exec("bluetoothctl disconnect " + value)
        } else {
            SystemService.exec("bluetoothctl connect " + value)
        }
    }
    onClosed: ShellState.btPopupOpen = false

    function scanBt() {
        scanProc.running = true
    }

    Process {
        id: scanProc
        command: [
            "sh", "-c",
            "conn=$(bluetoothctl devices Connected 2>/dev/null | awk '{print $2}'); " +
            "bluetoothctl devices 2>/dev/null | while read -r _ mac name; do " +
            "  [ -n \"$mac\" ] || continue; " +
            "  is_conn=0; for c in $conn; do [ \"$c\" = \"$mac\" ] && is_conn=1; done; " +
            "  printf '%s\\t%s\\t%s\\n' \"$is_conn\" \"$mac\" \"$name\"; " +
            "done"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const list = []
                let active = ""
                const lines = text.trim().split("\n").filter(l => l.length > 0)
                for (let i = 0; i < lines.length; i++) {
                    const parts = lines[i].split("\t")
                    if (parts.length < 3) continue
                    const isConn = parts[0] === "1"
                    const mac = parts[1]
                    const name = parts[2] || mac
                    if (isConn) active = mac
                    list.push({
                        label: name,
                        value: mac,
                        description: (isConn ? "Connected · " : "Paired · ") + mac
                    })
                }
                root.connectedMac = active
                root.devices = list
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.gap

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: Tokens.touchTarget
            color: ShellState.btEnabled ? Tokens.accent : Tokens.surfaceAlt
            radius: Tokens.radius

            Text {
                anchors.centerIn: parent
                text: ShellState.btEnabled ? "Bluetooth: On (click to disable)" : "Bluetooth: Off (click to enable)"
                color: ShellState.btEnabled ? Tokens.bg : Tokens.fg
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize
                font.bold: true
            }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    SystemService.toggleBt()
                    if (ShellState.btEnabled) root.scanBt()
                    else root.devices = []
                }
            }
        }

        Rectangle {
            implicitWidth: 72
            implicitHeight: Tokens.touchTarget
            color: Tokens.surfaceAlt
            radius: Tokens.radius

            Text {
                anchors.centerIn: parent
                text: "Refresh"
                color: Tokens.fg
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize
            }
            MouseArea {
                anchors.fill: parent
                onClicked: root.scanBt()
            }
        }
    }
}
