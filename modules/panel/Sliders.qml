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
            implicitHeight: Tokens.tabletMode ? 12 : 6
            color: Tokens.surfaceAlt
            radius: implicitHeight / 2

            Rectangle {
                width: Math.max(0, Math.min(track.width, track.width * (value / 100)))
                height: parent.height
                color: Tokens.accent
                radius: height / 2
            }

            Rectangle {
                x: Math.max(0, Math.min(track.width - width, track.width * (value / 100) - width / 2))
                anchors.verticalCenter: parent.verticalCenter
                width: Tokens.tabletMode ? 18 : 12
                height: width
                radius: width / 2
                color: Tokens.fg
            }

            MouseArea {
                anchors.fill: parent
                anchors.topMargin: -8
                anchors.bottomMargin: -8
                function updateFromX(mx) {
                    const next = Math.max(0, Math.min(100, Math.round((mx / track.width) * 100)))
                    if (next !== value) {
                        value = next
                        committed(value)
                    }
                }
                onPressed: mouse => updateFromX(mouse.x)
                onPositionChanged: mouse => { if (pressed) updateFromX(mouse.x) }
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
