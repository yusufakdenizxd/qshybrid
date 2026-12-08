pragma Singleton
import QtQuick

QtObject {
    property bool tabletMode: false
    property bool focusCanvas: false
    property string themeName: "gruvbox"

    readonly property var themes: ({
        gruvbox: {
            bg: "#282828",
            surface: "#3c3836",
            surfaceAlt: "#504945",
            border: "#665c54",
            fg: "#ebdbb2",
            fgMuted: "#a89984",
            accent: "#d79921",
            hoverBg: "#b8bb26",
            warn: "#fabd2f",
            danger: "#fb4934"
        },
        rosepine: {
            bg: "#191724",
            surface: "#1f1d2e",
            surfaceAlt: "#26233a",
            border: "#403d52",
            fg: "#e0def4",
            fgMuted: "#908caa",
            accent: "#c4a7e7",
            hoverBg: "#9ccfd8",
            warn: "#f6c177",
            danger: "#eb6f92"
        },
        tokyonight: {
            bg: "#1a1b26",
            surface: "#24283b",
            surfaceAlt: "#292e42",
            border: "#414868",
            fg: "#c0caf5",
            fgMuted: "#565f89",
            accent: "#7aa2f7",
            hoverBg: "#9ece6a",
            warn: "#e0af68",
            danger: "#f7768e"
        }
    })

    readonly property var palette: themes[themeName] || themes.gruvbox

    function cycleTheme() {
        const order = ["gruvbox", "rosepine", "tokyonight"]
        themeName = order[(order.indexOf(themeName) + 1) % order.length]
    }

    readonly property int motionMs: 0
    readonly property string fontFamily: "CaskaydiaCove Nerd Font"

    property color bg: (themes[themeName] || themes.gruvbox).bg
    property color surface: (themes[themeName] || themes.gruvbox).surface
    property color surfaceAlt: (themes[themeName] || themes.gruvbox).surfaceAlt
    property color border: (themes[themeName] || themes.gruvbox).border
    property color fg: (themes[themeName] || themes.gruvbox).fg
    property color fgMuted: (themes[themeName] || themes.gruvbox).fgMuted
    property color accent: (themes[themeName] || themes.gruvbox).accent
    property color hoverBg: (themes[themeName] || themes.gruvbox).hoverBg
    property color warn: (themes[themeName] || themes.gruvbox).warn
    property color danger: (themes[themeName] || themes.gruvbox).danger

    readonly property int barHeight: focusCanvas ? 24 : (tabletMode ? 42 : 28)
    readonly property int touchTarget: tabletMode ? 44 : 28
    readonly property int drawerWidth: tabletMode ? 480 : 380
    readonly property int gap: tabletMode ? 10 : 6
    readonly property int fontSize: tabletMode ? 16 : 14
    readonly property int radius: 4
}
