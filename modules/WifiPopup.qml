import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "../state"
import "../theme"
import "../services"

SearchSelectPopup {
    id: root

    property var networks: []
    property string connectedSsid: ""

    open: ShellState.wifiPopupOpen
    searchPlaceholder: "Search Wi-Fi networks..."
    emptyText: ShellState.wifiEnabled ? "No networks found" : "Wi-Fi is disabled"
    activeValue: connectedSsid
    items: networks

    onOpenChanged: {
        if (open) scanWifi()
    }

    onSelected: value => {
        const safe = value.replace(/'/g, "'\\''")
        if (value === connectedSsid) {
            SystemService.exec("nmcli con down id '" + safe + "'")
        } else {
            SystemService.exec("nmcli dev wifi connect '" + safe + "'")
        }
    }
    onClosed: ShellState.wifiPopupOpen = false

    function scanWifi() {
        scanProc.running = true
    }

    Process {
        id: scanProc
        command: ["sh", "-c", "nmcli -t -f IN-USE,SSID,SIGNAL,SECURITY dev wifi list 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                const seen = {}
                const list = []
                let active = ""
                const lines = text.trim().split("\n")
                for (let i = 0; i < lines.length; i++) {
                    const parts = lines[i].split(":")
                    if (parts.length < 4) continue
                    const inUse = parts[0] === "*"
                    const ssid = parts[1]
                    if (!ssid || seen[ssid]) continue
                    seen[ssid] = true
                    if (inUse) active = ssid
                    const sig = parts[2] || "0"
                    const sec = parts[3] || "Open"
                    list.push({
                        label: ssid,
                        value: ssid,
                        description: (inUse ? "Connected · " : "") + sig + "% · " + sec
                    })
                }
                root.connectedSsid = active
                root.networks = list
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.gap

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: Tokens.touchTarget
            color: ShellState.wifiEnabled ? Tokens.accent : Tokens.surfaceAlt
            radius: Tokens.radius

            Text {
                anchors.centerIn: parent
                text: ShellState.wifiEnabled ? "Wi-Fi: On (click to disable)" : "Wi-Fi: Off (click to enable)"
                color: ShellState.wifiEnabled ? Tokens.bg : Tokens.fg
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize
                font.bold: true
            }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    SystemService.toggleWifi()
                    if (ShellState.wifiEnabled) root.scanWifi()
                    else root.networks = []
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
                onClicked: root.scanWifi()
            }
        }
    }
}
