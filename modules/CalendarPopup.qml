import QtQuick
import QtQuick.Layouts
import Quickshell
import "../state"
import "../theme"

PanelWindow {
    id: root

    visible: ShellState.calendarOpen
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"

    property date displayDate: new Date()

    function shiftMonth(delta) {
        const d = new Date(displayDate.getFullYear(), displayDate.getMonth() + delta, 1)
        displayDate = d
    }

    function buildDays(d) {
        const year = d.getFullYear()
        const month = d.getMonth()
        const firstDay = new Date(year, month, 1)
        const startOffset = (firstDay.getDay() + 6) % 7 // Monday = 0
        const daysInMonth = new Date(year, month + 1, 0).getDate()
        const today = new Date()

        const cells = []
        for (let i = 0; i < startOffset; i++) {
            cells.push({ day: "", isToday: false })
        }
        for (let day = 1; day <= daysInMonth; day++) {
            const isToday = (year === today.getFullYear() && month === today.getMonth() && day === today.getDate())
            cells.push({ day: String(day), isToday: isToday })
        }
        return cells
    }

    onVisibleChanged: {
        if (visible) displayDate = new Date()
    }

    MouseArea {
        anchors.fill: parent
        onClicked: ShellState.calendarOpen = false
    }

    Rectangle {
        anchors {
            top: parent.top
            horizontalCenter: parent.horizontalCenter
        }
        width: 260
        height: calCol.implicitHeight + Tokens.gap * 4
        color: Tokens.surface
        border.color: Tokens.border
        radius: Tokens.radius

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            id: calCol
            anchors {
                fill: parent
                margins: Tokens.gap * 2
            }
            spacing: Tokens.gap

            RowLayout {
                Layout.fillWidth: true

                Rectangle {
                    implicitWidth: 26
                    implicitHeight: 26
                    color: Tokens.surfaceAlt
                    border.color: Tokens.border
                    radius: Tokens.radius

                    Text {
                        anchors.centerIn: parent
                        text: "<"
                        color: Tokens.fg
                        font.family: Tokens.fontFamily
                        font.pixelSize: Tokens.fontSize
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.shiftMonth(-1)
                    }
                }

                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: Qt.formatDate(root.displayDate, "MMMM yyyy")
                    color: Tokens.fg
                    font.family: Tokens.fontFamily
                    font.pixelSize: Tokens.fontSize
                    font.bold: true
                }

                Rectangle {
                    implicitWidth: 26
                    implicitHeight: 26
                    color: Tokens.surfaceAlt
                    border.color: Tokens.border
                    radius: Tokens.radius

                    Text {
                        anchors.centerIn: parent
                        text: ">"
                        color: Tokens.fg
                        font.family: Tokens.fontFamily
                        font.pixelSize: Tokens.fontSize
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.shiftMonth(1)
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 7
                columnSpacing: 4
                rowSpacing: 4

                Repeater {
                    model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
                    Text {
                        required property string modelData
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: modelData
                        color: Tokens.fgMuted
                        font.family: Tokens.fontFamily
                        font.pixelSize: Tokens.fontSize - 1
                    }
                }

                Repeater {
                    model: root.buildDays(root.displayDate)
                    Rectangle {
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: 26
                        color: modelData.isToday ? Tokens.accent : "transparent"
                        radius: Tokens.radius

                        Text {
                            anchors.centerIn: parent
                            text: modelData.day
                            color: modelData.isToday ? Tokens.bg : Tokens.fg
                            font.family: Tokens.fontFamily
                            font.pixelSize: Tokens.fontSize
                            font.bold: modelData.isToday
                        }
                    }
                }
            }
        }
    }
}
