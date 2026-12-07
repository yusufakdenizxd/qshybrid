import QtQuick
import QtQuick.Layouts
import Quickshell
import "../state"
import "../theme"
import "../services"

PanelWindow {
    anchors { top: true; left: true; right: true }
    implicitHeight: Tokens.barHeight
    color: Tokens.bg

    Rectangle {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 1
        color: Tokens.border
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Tokens.gap
        anchors.rightMargin: Tokens.gap
        spacing: Tokens.gap

        Repeater {
            model: ShellState.workspaces
            Rectangle {
                required property var modelData
                implicitWidth: Math.max(Tokens.touchTarget, wsText.implicitWidth + 14)
                implicitHeight: Tokens.barHeight - 4
                color: modelData.focused ? Tokens.accent : Tokens.surface
                border.color: modelData.focused ? Tokens.accent : Tokens.border
                radius: Tokens.radius

                Text {
                    id: wsText
                    anchors.centerIn: parent
                    text: modelData.name
                    color: modelData.focused ? Tokens.bg : Tokens.fg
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

        Text {
            Layout.fillWidth: true
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
            text: Tokens.focusCanvas
                ? "CANVAS"
                : (ShellState.activeTitle || ShellState.activeApp)
            color: Tokens.focusCanvas ? Tokens.warn : Tokens.fgMuted
            font.family: Tokens.fontFamily
            font.pixelSize: Tokens.fontSize
        }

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

        Text {
            visible: !Tokens.focusCanvas
            text: (ShellState.batteryCharging ? "+" : "") + ShellState.batteryPercent + "%"
            color: ShellState.batteryPercent <= 15 ? Tokens.danger : Tokens.fg
            font.family: Tokens.fontFamily
            font.pixelSize: Tokens.fontSize
        }

        Text {
            id: clockText
            visible: !Tokens.focusCanvas
            text: Qt.formatTime(new Date(), "HH:mm")
            color: Tokens.fg
            font.family: Tokens.fontFamily
            font.pixelSize: Tokens.fontSize

            Timer {
                interval: 30000
                running: clockText.visible
                repeat: true
                onTriggered: clockText.text = Qt.formatTime(new Date(), "HH:mm")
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

    Component.onCompleted: SwayService.refresh()
}
