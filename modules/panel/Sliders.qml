import QtQuick
import QtQuick.Layouts
import "../../state"
import "../../theme"
import "../../services"

ColumnLayout {
    spacing: Tokens.gap

    component TouchSlider: ColumnLayout {
        property string label: ""
        property int value: 50
        signal committed(int val)

        spacing: 4

        RowLayout {
            Layout.fillWidth: true
            Text {
                text: label
                color: Tokens.fgMuted
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize
            }
            Item { Layout.fillWidth: true }
            Text {
                text: value + "%"
                color: Tokens.fg
                font.family: Tokens.fontFamily
                font.pixelSize: Tokens.fontSize
            }
        }

        Rectangle {
            id: track
            Layout.fillWidth: true
            implicitHeight: Tokens.tabletMode ? 32 : 22
            color: Tokens.bg
            border.color: Tokens.border
            radius: Tokens.radius

            Rectangle {
                width: Math.max(0, Math.min(track.width, track.width * (value / 100)))
                height: parent.height
                color: Tokens.accent
                radius: Tokens.radius
            }

            MouseArea {
                anchors.fill: parent
                function updateFromX(mx) {
                    value = Math.max(0, Math.min(100, Math.round((mx / track.width) * 100)))
                }
                onPressed: mouse => updateFromX(mouse.x)
                onPositionChanged: mouse => { if (pressed) updateFromX(mouse.x) }
                onReleased: committed(value)
            }
        }
    }

    TouchSlider {
        Layout.fillWidth: true
        label: "Brightness"
        value: ShellState.brightness
        onCommitted: val => SystemService.setBrightness(val)
    }

    TouchSlider {
        Layout.fillWidth: true
        label: "Volume"
        value: ShellState.volume
        onCommitted: val => SystemService.setVolume(val)
    }
}
