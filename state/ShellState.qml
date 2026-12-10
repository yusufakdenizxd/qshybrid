pragma Singleton
import QtQuick
import "../theme"

QtObject {
    property bool tabletMode: false
    property bool rotationLocked: false
    property bool focusCanvas: false
    property bool panelOpen: false
    property bool calendarOpen: false
    property bool themePopupOpen: false
    property bool wallpaperPopupOpen: false
    property bool launcherOpen: false
    property bool wifiPopupOpen: false
    property bool btPopupOpen: false
    property bool screenshotOpen: false
    property bool oskVisible: false

    property var workspaces: [
        { num: 1, name: "1", focused: true },
        { num: 2, name: "2", focused: false }
    ]
    property string activeApp: ""
    property string activeTitle: ""
    property string wallpaperPath: ""

    property int batteryPercent: 0
    property bool batteryCharging: false
    property string batteryTimeLeft: ""
    property int cpuPercent: 0
    property int ramPercent: 0
    property int ramUsedMb: 0
    property int ramTotalMb: 0
    property int brightness: 50
    property int volume: 40
    property bool muted: false
    property bool wifiEnabled: true
    property bool btEnabled: false
    property string powerProfile: "balanced"
    property bool dnd: false
    property var notifications: []

    property bool _savedRotationLock: false

    onTabletModeChanged: Tokens.tabletMode = tabletMode
    onFocusCanvasChanged: {
        Tokens.focusCanvas = focusCanvas
        if (focusCanvas) {
            _savedRotationLock = rotationLocked
            rotationLocked = true
        } else {
            rotationLocked = _savedRotationLock
        }
    }
}
