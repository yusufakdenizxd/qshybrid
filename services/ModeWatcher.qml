pragma Singleton
import QtQuick
import "../state"

Item {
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
}
