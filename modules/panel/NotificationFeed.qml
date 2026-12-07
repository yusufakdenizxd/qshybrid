import QtQuick
import QtQuick.Layouts
import "../../state"
import "../../theme"
import "../../services"

ColumnLayout {
    spacing: Tokens.gap

    RowLayout {
        Layout.fillWidth: true
        Text {
            text: "Notifications"
            color: Tokens.fgMuted
            font.family: Tokens.fontFamily
            font.pixelSize: Tokens.fontSize
        }
        Item { Layout.fillWidth: true }
        Rectangle {
            visible: ShellState.notifications.length > 0
            implicitWidth: 64
            implicitHeight: Tokens.tabletMode ? 34 : 24
            color: Tokens.surfaceAlt
            border.color: Tokens.border
            radius: Tokens.radius

            Text {
                anchors.centerIn: parent
                text: "clear"
                color: Tokens.fg
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize
            }
            MouseArea {
                anchors.fill: parent
                onClicked: SystemService.clearNotifications()
            }
        }
    }

    Text {
        visible: ShellState.notifications.length === 0
        text: "Empty"
        color: Tokens.fgMuted
        font.family: Tokens.fontFamily
        font.pixelSize: Tokens.fontSize
    }

    Repeater {
        model: ShellState.notifications.slice(0, 4)
        Rectangle {
            required property var modelData
            Layout.fillWidth: true
            implicitHeight: 40
            color: Tokens.bg
            border.color: Tokens.border
            radius: Tokens.radius

            Text {
                anchors.fill: parent
                anchors.margins: 8
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                text: modelData.summary || ""
                color: Tokens.fg
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize
            }
        }
    }
}
