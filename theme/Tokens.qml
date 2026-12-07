pragma Singleton
import QtQuick

QtObject {
    property bool tabletMode: false
    property bool focusCanvas: false

    readonly property int motionMs: 0
    readonly property string fontFamily: "CaskaydiaCove Nerd Font"

    readonly property color bg: "#1d2021"
    readonly property color surface: "#282828"
    readonly property color surfaceAlt: "#32302f"
    readonly property color border: "#504945"
    readonly property color fg: "#ebdbb2"
    readonly property color fgMuted: "#a89984"
    readonly property color accent: "#83a598"
    readonly property color warn: "#fabd2f"
    readonly property color danger: "#fb4934"

    readonly property int barHeight: focusCanvas ? 24 : (tabletMode ? 42 : 28)
    readonly property int touchTarget: tabletMode ? 44 : 28
    readonly property int drawerWidth: tabletMode ? 480 : 380
    readonly property int gap: tabletMode ? 10 : 6
    readonly property int fontSize: tabletMode ? 14 : 12
    readonly property int radius: 4
}
