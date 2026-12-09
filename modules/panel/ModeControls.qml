import QtQuick
import QtQuick.Layouts
import "../../state"
import "../../theme"
import "../../services"

GridLayout {
    columns: 2
    columnSpacing: Tokens.gap
    rowSpacing: Tokens.gap

    component ModeBtn: Rectangle {
        property string label: ""
        property bool active: false
        signal triggered()

        Layout.fillWidth: true
        implicitHeight: Tokens.touchTarget
        color: active ? Tokens.accent : Tokens.surfaceAlt
        radius: Tokens.radius * 1.5

        Text {
            anchors.centerIn: parent
            text: parent.label
            color: parent.active ? Tokens.bg : Tokens.fg
            font.family: Tokens.fontFamily
            font.pixelSize: Tokens.fontSize
            font.bold: parent.active
        }
        MouseArea {
            anchors.fill: parent
            onClicked: parent.triggered()
        }
    }

    ModeBtn {
        label: "Tablet"
        active: ShellState.tabletMode
        onTriggered: ModeWatcher.toggleTabletMode()
    }
    ModeBtn {
        label: "Rot Lock"
        active: ShellState.rotationLocked
        onTriggered: ShellState.rotationLocked = !ShellState.rotationLocked
    }
    ModeBtn {
        label: "Canvas"
        active: ShellState.focusCanvas
        onTriggered: ShellState.focusCanvas = !ShellState.focusCanvas
    }
    ModeBtn {
        label: "Launcher"
        active: ShellState.launcherOpen
        onTriggered: {
            ShellState.panelOpen = false
            ShellState.launcherOpen = true
        }
    }
}
