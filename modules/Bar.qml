import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../state"
import "../theme"
import "../services"

PanelWindow {
    anchors { top: true; left: true; right: true }
    implicitHeight: Tokens.barHeight
    color: Tokens.bg

    Text {
        id: clockText
        anchors.centerIn: parent
        text: Tokens.focusCanvas ? "CANVAS" : Qt.formatTime(new Date(), "HH:mm")
        color: Tokens.focusCanvas ? Tokens.warn : Tokens.fg
        font.family: Tokens.fontFamily
        font.pixelSize: Tokens.fontSize
        font.bold: true

        Timer {
            interval: 30000
            running: true
            repeat: true
            onTriggered: clockText.text = Tokens.focusCanvas ? "CANVAS" : Qt.formatTime(new Date(), "HH:mm")
        }

        MouseArea {
            id: clockMouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: ShellState.calendarOpen = !ShellState.calendarOpen
        }
    }

    PanelWindow {
        visible: clockMouse.containsMouse && !ShellState.calendarOpen
        anchors { top: true }
        margins.top: Tokens.barHeight + 4
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        color: "transparent"
        implicitWidth: dateTipText.implicitWidth + Tokens.gap * 3
        implicitHeight: dateTipText.implicitHeight + Tokens.gap * 2

        Rectangle {
            anchors.fill: parent
            color: Tokens.surface
            border.color: Tokens.border
            radius: Tokens.radius

            Text {
                id: dateTipText
                anchors.centerIn: parent
                text: Qt.formatDate(new Date(), "ddd, MMM d yyyy")
                color: Tokens.fg
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize
            }
        }
    }

    PanelWindow {
        visible: batMouse.containsMouse
        anchors { top: true; right: true }
        margins.top: Tokens.barHeight + 4
        margins.right: Tokens.gap * 2
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        color: "transparent"
        implicitWidth: batTipText.implicitWidth + Tokens.gap * 3
        implicitHeight: batTipText.implicitHeight + Tokens.gap * 2

        Rectangle {
            anchors.fill: parent
            color: Tokens.surface
            border.color: Tokens.border
            radius: Tokens.radius

            Text {
                id: batTipText
                anchors.centerIn: parent
                text: ShellState.batteryTimeLeft
                    ? ((ShellState.batteryCharging ? "Full in " : "Left: ") + ShellState.batteryTimeLeft)
                    : (ShellState.batteryCharging ? "Charging" : "On battery")
                color: Tokens.fg
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Tokens.gap
        anchors.rightMargin: Tokens.gap
        spacing: Tokens.gap

        Repeater {
            model: ShellState.workspaces
            Item {
                required property var modelData
                implicitWidth: Tokens.tabletMode ? Tokens.touchTarget : (wsText.implicitWidth + 8)
                implicitHeight: Tokens.barHeight - 4

                Text {
                    id: wsText
                    anchors.centerIn: parent
                    text: modelData.name
                    color: modelData.focused ? Tokens.accent : Tokens.fgMuted
                    font.family: Tokens.fontFamily
                    font.pixelSize: Tokens.fontSize
                    font.bold: modelData.focused
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: SwayService.focusWorkspace(modelData.num)
                }
            }
        }

        Item { Layout.fillWidth: true }

        Rectangle {
            visible: Tokens.focusCanvas
            implicitWidth: 72
            implicitHeight: Tokens.barHeight - 4
            color: Tokens.surface
            border.color: Tokens.warn
            radius: Tokens.radius

            Text {
                anchors.centerIn: parent
                text: "exit"
                color: Tokens.warn
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize
            }
            MouseArea {
                anchors.fill: parent
                onClicked: ShellState.focusCanvas = false
            }
        }

        RowLayout {
            visible: !Tokens.focusCanvas
            spacing: Tokens.gap * 2

            Text {
                text: "BRI " + ShellState.brightness + "%"
                color: Tokens.fgMuted
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize
            }

            Text {
                text: "VOL " + ShellState.volume + "%"
                color: ShellState.muted ? Tokens.danger : Tokens.fg
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize
            }

            Text {
                text: "CPU " + ShellState.cpuPercent + "%"
                color: Tokens.fgMuted
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize
            }

            Text {
                text: "RAM " + ShellState.ramPercent + "%"
                color: Tokens.fgMuted
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize
            }

            Text {
                text: ShellState.wifiEnabled ? "WiFi" : "No WiFi"
                color: ShellState.wifiEnabled ? Tokens.fg : Tokens.fgMuted
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize
            }

            Text {
                id: batText
                text: (ShellState.batteryCharging ? "+" : "") + "BAT " + ShellState.batteryPercent + "%"
                color: ShellState.batteryPercent <= 15 ? Tokens.danger : Tokens.fg
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize

                MouseArea {
                    id: batMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: SystemService.refreshBattery()
                }
            }
        }

        Rectangle {
            implicitWidth: Math.max(Tokens.touchTarget, 54)
            implicitHeight: Tokens.barHeight - 4
            color: ShellState.panelOpen ? Tokens.accent : Tokens.surface
            border.color: Tokens.border
            radius: Tokens.radius

            Text {
                anchors.centerIn: parent
                text: ShellState.tabletMode ? "T·≡" : "≡"
                color: ShellState.panelOpen ? Tokens.bg : Tokens.fg
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize
                font.bold: true
            }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    ShellState.panelOpen = !ShellState.panelOpen
                    if (ShellState.panelOpen) SystemService.refreshPanelStats()
                }
            }
        }
    }

    Component.onCompleted: {
        SwayService.refresh()
        SystemService.refreshSysStats()
    }
}
