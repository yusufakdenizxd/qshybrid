import QtQuick
import QtQuick.Layouts
import "../../state"
import "../../theme"
import "../../services"

GridLayout {
    columns: 2
    columnSpacing: Tokens.gap
    rowSpacing: Tokens.gap

    component ToggleBtn: Rectangle {
        property string label: ""
        property bool active: false
        signal triggered()

        Layout.fillWidth: true
        implicitHeight: Tokens.touchTarget
        color: active ? Tokens.surfaceAlt : Tokens.bg
        border.color: active ? Tokens.accent : Tokens.border
        radius: Tokens.radius

        Text {
            anchors.centerIn: parent
            text: parent.label
            color: parent.active ? Tokens.fg : Tokens.fgMuted
            font.family: Tokens.fontFamily
            font.pixelSize: Tokens.fontSize
        }
        MouseArea {
            anchors.fill: parent
            onClicked: parent.triggered()
        }
    }

    ToggleBtn {
        label: "Wi-Fi"
        active: ShellState.wifiEnabled
        onTriggered: SystemService.toggleWifi()
    }
    ToggleBtn {
        label: "Bluetooth"
        active: ShellState.btEnabled
        onTriggered: SystemService.toggleBt()
    }
    ToggleBtn {
        label: ShellState.powerProfile
        active: ShellState.powerProfile !== "power-saver"
        onTriggered: SystemService.cyclePowerProfile()
    }
    ToggleBtn {
        label: "DND"
        active: ShellState.dnd
        onTriggered: ShellState.dnd = !ShellState.dnd
    }
    ToggleBtn {
        Layout.columnSpan: 2
        label: "Theme: " + Tokens.themeName
        active: true
        onTriggered: Tokens.cycleTheme()
    }
}
