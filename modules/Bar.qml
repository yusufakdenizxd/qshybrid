import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../state"
import "../theme"
import "../services"

PanelWindow {
    id: barRoot
    property string rightTip: ""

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
        visible: barRoot.rightTip !== "" || batMouse.containsMouse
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
                text: batMouse.containsMouse
                    ? (ShellState.batteryTimeLeft
                        ? ((ShellState.batteryCharging ? "Full in " : "Left: ") + ShellState.batteryTimeLeft)
                        : (ShellState.batteryCharging ? "Charging" : "On battery"))
                    : barRoot.rightTip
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
                implicitWidth: wsText.implicitWidth + Math.round(8 * Tokens.barHeight / 28)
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
                    onClicked: SwayService.focusWorkspace(modelData.name)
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
                text: "󰃠 " + ShellState.brightness + "%"
                color: Tokens.fgMuted
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: barRoot.rightTip = "Brightness: " + ShellState.brightness + "%"
                    onExited: barRoot.rightTip = ""
                }
            }

            Text {
                text: ShellState.muted ? "󰖁 muted" : ("󰕾 " + ShellState.volume + "%")
                color: ShellState.muted ? Tokens.danger : Tokens.fg
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: barRoot.rightTip = ShellState.muted ? "Volume: Muted (click to unmute)" : ("Volume: " + ShellState.volume + "% (click to mute)")
                    onExited: barRoot.rightTip = ""
                    onClicked: SystemService.toggleMute()
                }
            }

            Text {
                text: " " + ShellState.cpuPercent + "%"
                color: Tokens.fgMuted
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: barRoot.rightTip = "CPU Usage: " + ShellState.cpuPercent + "%"
                    onExited: barRoot.rightTip = ""
                }
            }

            Text {
                text: " " + ShellState.ramPercent + "%"
                color: Tokens.fgMuted
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: barRoot.rightTip = "RAM: " + ShellState.ramUsedMb + " / " + ShellState.ramTotalMb + " MB (" + ShellState.ramPercent + "%)"
                    onExited: barRoot.rightTip = ""
                }
            }

            Text {
                text: ShellState.wifiEnabled ? "󰤨" : "󰤭"
                color: ShellState.wifiEnabled ? Tokens.fg : Tokens.fgMuted
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize + 1

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: barRoot.rightTip = ShellState.wifiEnabled ? "Wi-Fi: Connected (click for networks)" : "Wi-Fi: Off (click for networks)"
                    onExited: barRoot.rightTip = ""
                    onClicked: {
                        barRoot.rightTip = ""
                        ShellState.wifiPopupOpen = !ShellState.wifiPopupOpen
                    }
                }
            }

            Text {
                text: ShellState.btEnabled ? "󰂯" : "󰂲"
                color: ShellState.btEnabled ? Tokens.fg : Tokens.fgMuted
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize + 1

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: barRoot.rightTip = ShellState.btEnabled ? "Bluetooth: On (click for devices)" : "Bluetooth: Off (click for devices)"
                    onExited: barRoot.rightTip = ""
                    onClicked: {
                        barRoot.rightTip = ""
                        ShellState.btPopupOpen = !ShellState.btPopupOpen
                    }
                }
            }

            Text {
                id: batText
                text: (ShellState.batteryCharging ? "󰂄 " : "󰁹 ") + ShellState.batteryPercent + "%"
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

        Item {
            implicitWidth: Tokens.touchTarget
            implicitHeight: Tokens.barHeight - 4

            Text {
                anchors.centerIn: parent
                text: "󰍜"
                color: ShellState.panelOpen ? Tokens.accent : Tokens.fg
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize + 2
                font.bold: ShellState.panelOpen
            }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onEntered: barRoot.rightTip = "Control Center"
                onExited: barRoot.rightTip = ""
                onClicked: {
                    barRoot.rightTip = ""
                    ShellState.panelOpen = !ShellState.panelOpen
                    if (ShellState.panelOpen) SystemService.refreshPanelStats()
                }
            }
        }
    }

    Component.onCompleted: {
        SwayService.refresh()
        SystemService.refreshSysStats()
        ModeWatcher.init()
    }
}
