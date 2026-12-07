import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../state"
import "../theme"
import "../services"

SearchSelectPopup {
    id: root

    property string folderPath: Quickshell.env("HOME") + "/Pictures"
    property var wallpapers: []
    property string _savedWallpaper: ShellState.wallpaperPath

    open: ShellState.wallpaperPopupOpen
    title: "Select Wallpaper"
    searchPlaceholder: "Search wallpapers..."
    emptyText: "No images found"
    activeValue: _savedWallpaper.replace(/^file:\/\//, "")
    items: wallpapers.map(path => ({
        label: path.split("/").pop(),
        value: path
    }))

    onOpenChanged: {
        if (open) {
            _savedWallpaper = ShellState.wallpaperPath
            if (wallpapers.length === 0) scanFolder()
        }
    }
    onPreviewed: value => ShellState.wallpaperPath = "file://" + value
    onPreviewEnded: ShellState.wallpaperPath = _savedWallpaper
    onSelected: value => {
        _savedWallpaper = "file://" + value
        SystemService.setWallpaper(value)
    }
    onClosed: ShellState.wallpaperPopupOpen = false

    function scanFolder() {
        const safe = folderPath.trim().replace(/'/g, "'\\''")
        scanProc.command = [
            "sh", "-c",
            "find '" + safe + "' -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \\) 2>/dev/null | sort"
        ]
        scanProc.running = true
    }

    Process {
        id: scanProc
        stdout: StdioCollector {
            onStreamFinished: {
                root.wallpapers = text.trim().split("\n").filter(l => l.length > 0)
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.gap

        TextField {
            id: folderInput
            Layout.fillWidth: true
            text: root.folderPath
            color: Tokens.fg
            font.family: Tokens.fontFamily
            font.pixelSize: Tokens.fontSize
            background: Rectangle {
                color: Tokens.surfaceAlt
                border.color: Tokens.border
                radius: Tokens.radius
            }
            onAccepted: {
                root.folderPath = text
                root.scanFolder()
            }
        }

        Rectangle {
            implicitWidth: 64
            implicitHeight: folderInput.implicitHeight
            color: Tokens.accent
            radius: Tokens.radius

            Text {
                anchors.centerIn: parent
                text: "Load"
                color: Tokens.bg
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize
                font.bold: true
            }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    root.folderPath = folderInput.text
                    root.scanFolder()
                }
            }
        }
    }
}
