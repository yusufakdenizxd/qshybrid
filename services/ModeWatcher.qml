pragma Singleton
import QtQuick
import Quickshell.Io
import "../state"

Item {
    id: root

    function init() {
        checkProc.running = true
    }

    function setTabletMode(enabled) {
        ShellState.tabletMode = enabled
        if (!enabled) {
            SwayService.setTransform("normal")
            if (ShellState.oskVisible) SystemService.toggleOsk()
        }
    }

    function toggleTabletMode() {
        setTabletMode(!ShellState.tabletMode)
    }

    Process {
        id: checkProc
        command: ["sh", "-c", "cat /sys/devices/platform/thinkpad_acpi/hotkey_tablet_mode 2>/dev/null || echo 0"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.setTabletMode(text.trim() === "1")
            }
        }
    }

    IpcHandler {
        target: "mode"
        function tabletOn() { root.setTabletMode(true) }
        function tabletOff() { root.setTabletMode(false) }
        function toggle() { root.toggleTabletMode() }
    }

    Component.onCompleted: init()
}
