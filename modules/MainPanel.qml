import QtQuick
import QtQuick.Layouts
import Quickshell
import "../state"
import "../theme"
import "../services"
import "./panel"

PanelWindow {
    visible: ShellState.panelOpen
    anchors { top: true; bottom: true; left: true; right: true }
    margins.top: Tokens.barHeight
    color: "transparent"

    MouseArea {
        anchors.fill: parent
        onClicked: ShellState.panelOpen = false
    }

    Rectangle {
        id: drawer
        anchors { top: parent.top; bottom: parent.bottom; right: parent.right }
        width: Tokens.drawerWidth
        color: Tokens.surface
        border.color: Tokens.border

        MouseArea { anchors.fill: parent }

        Loader {
            anchors.fill: parent
            anchors.margins: Tokens.gap * 2
            active: ShellState.panelOpen

            sourceComponent: ColumnLayout {
                spacing: Tokens.gap * 2
                property string pendingAction: ""

                ModeControls { Layout.fillWidth: true }
                QuickToggles { Layout.fillWidth: true }
                Sliders { Layout.fillWidth: true }
                NotificationFeed { Layout.fillWidth: true }

                Item { Layout.fillHeight: true }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.gap

                    Text {
                        text: "BAT " + ShellState.batteryPercent + "%"
                        color: Tokens.fgMuted
                        font.family: Tokens.fontFamily
                        font.pixelSize: Tokens.fontSize
                    }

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

                            implicitWidth: Tokens.tabletMode ? 76 : 62
                            implicitHeight: Tokens.touchTarget
                            color: armed ? Tokens.danger : Tokens.bg
                            border.color: armed ? Tokens.danger : Tokens.border
                            radius: Tokens.radius

                            Text {
                                anchors.centerIn: parent
                                text: armed ? "Confirm" : modelData.label
                                color: armed ? Tokens.bg : Tokens.fg
                                font.family: Tokens.fontFamily
                                font.pixelSize: Tokens.fontSize
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    if (ShellState.tabletMode && !armed) {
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
