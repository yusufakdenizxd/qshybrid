import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../state"
import "../theme"
import "../services"
import "./panel"

PanelWindow {
    visible: ShellState.panelOpen
    anchors { top: true; bottom: true; left: true; right: true }
    WlrLayershell.keyboardFocus: ShellState.panelOpen && !ShellState.themePopupOpen && !ShellState.wallpaperPopupOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    color: "transparent"

    Item {
        anchors.fill: parent
        focus: ShellState.panelOpen && !ShellState.themePopupOpen && !ShellState.wallpaperPopupOpen
        Keys.onEscapePressed: ShellState.panelOpen = false

        MouseArea {
            anchors.fill: parent
            onClicked: ShellState.panelOpen = false
        }
    }

    Rectangle {
        id: drawer
        anchors {
            top: parent.top
            right: parent.right
            margins: Tokens.gap
        }
        width: Tokens.drawerWidth
        height: Math.min(parent.height - Tokens.gap * 2, loader.implicitHeight + Tokens.gap * 4)
        color: Tokens.surface
        border.color: Tokens.border
        radius: Tokens.radius * 2

        MouseArea { anchors.fill: parent }

        Loader {
            id: loader
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: Tokens.gap * 2
            }
            active: ShellState.panelOpen

            sourceComponent: ColumnLayout {
                spacing: Tokens.gap * 2
                property string pendingAction: ""

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "Control Center"
                        color: Tokens.fg
                        font.family: Tokens.fontFamily
                        font.pixelSize: Tokens.fontSize + 1
                        font.bold: true
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: "BAT " + ShellState.batteryPercent + "%"
                        color: ShellState.batteryPercent <= 15 ? Tokens.danger : Tokens.fgMuted
                        font.family: Tokens.fontFamily
                        font.pixelSize: Tokens.fontSize
                    }
                }

                ModeControls { Layout.fillWidth: true }
                QuickToggles { Layout.fillWidth: true }
                Sliders { Layout.fillWidth: true }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: Tokens.border
                    opacity: 0.5
                }

                NotificationFeed { Layout.fillWidth: true }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.gap

                    Item { Layout.fillWidth: true }

                    Repeater {
                        model: [
                            { id: "lock", label: "Lock", cmd: "swaylock" },
                            { id: "sleep", label: "Sleep", cmd: "systemctl suspend" },
                            { id: "reboot", label: "Reboot", cmd: "systemctl reboot" }
                        ]
                        Rectangle {
                            required property var modelData
                            property bool armed: pendingAction === modelData.id

                            implicitWidth: Math.max(Tokens.tabletMode ? 76 : 62, powerBtnText.implicitWidth + Tokens.gap * 3)
                            implicitHeight: Tokens.touchTarget
                            color: armed ? Tokens.danger : Tokens.surfaceAlt
                            radius: Tokens.radius * 1.5

                            Text {
                                id: powerBtnText
                                anchors.centerIn: parent
                                text: armed ? "Are you sure?" : modelData.label
                                color: armed ? Tokens.bg : Tokens.fgMuted
                                font.family: Tokens.fontFamily
                                font.pixelSize: Tokens.fontSize
                                font.bold: armed
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    if ((modelData.id === "sleep" || modelData.id === "reboot") && !armed) {
                                        pendingAction = modelData.id
                                    } else {
                                        pendingAction = ""
                                        ShellState.panelOpen = false
                                        SystemService.exec(modelData.cmd)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
