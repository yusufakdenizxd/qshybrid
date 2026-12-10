pragma Singleton
import QtQuick
import Quickshell.Io
import "../state"

Item {
    id: root

    function exec(cmd) {
        console.log("[SystemService.exec]", cmd)
        runner.command = ["sh", "-c", cmd]
        runner.running = true
    }

    function refreshBattery() { batProc.running = true }
    function refreshSysStats() { sysProc.running = true }

    function refreshPanelStats() {
        volProc.running = true
        briProc.running = true
    }

    function setBrightness(pct) {
        const v = Math.max(5, Math.min(100, Math.round(pct)))
        ShellState.brightness = v
        exec("brightnessctl set " + v + "%")
    }

    function setVolume(pct) {
        const v = Math.max(0, Math.min(100, Math.round(pct)))
        ShellState.volume = v
        exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ " + (v / 100).toFixed(2))
    }

    function toggleMute() {
        ShellState.muted = !ShellState.muted
        exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
    }

    function toggleWifi() {
        ShellState.wifiEnabled = !ShellState.wifiEnabled
        exec("nmcli radio wifi " + (ShellState.wifiEnabled ? "on" : "off"))
    }

    function toggleBt() {
        ShellState.btEnabled = !ShellState.btEnabled
        exec("bluetoothctl power " + (ShellState.btEnabled ? "on" : "off"))
    }

    function cyclePowerProfile() {
        const order = ["power-saver", "balanced", "performance"]
        const next = order[(order.indexOf(ShellState.powerProfile) + 1) % order.length]
        ShellState.powerProfile = next
        exec("powerprofilesctl set " + next)
    }

    function toggleOsk() {
        ShellState.oskVisible = !ShellState.oskVisible
        if (ShellState.oskVisible) {
            exec("pkill -x wvkbd-mobintl || wvkbd-mobintl -L 260 &")
        } else {
            exec("pkill -x wvkbd-mobintl")
        }
    }

    function clearNotifications() {
        ShellState.notifications = []
    }

    function setWallpaper(path) {
        ShellState.wallpaperPath = "file://" + path
        const safe = path.replace(/'/g, "'\\''")
        exec("STATE=\"${XDG_STATE_HOME:-$HOME/.local/state}/qshybrid\"; mkdir -p \"$STATE\" && printf '%s\\n' '" + safe + "' > \"$STATE/wallpaper\"")
    }

    Process {
        id: runner
        stderr: SplitParser {
            onRead: data => console.warn("[SystemService.stderr]", data)
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                console.warn("[SystemService.exit]", exitCode, exitStatus)
            }
        }
    }

    Process {
        id: batProc
        command: ["sh", "-c", "cat /sys/class/power_supply/BAT*/capacity 2>/dev/null | head -n1; cat /sys/class/power_supply/BAT*/status 2>/dev/null | head -n1; upower -i \"$(upower -e 2>/dev/null | grep -m1 BAT)\" 2>/dev/null | awk -F: '/time to empty|time to full/{gsub(/^[ \\t]+/, \"\", $2); print $2; exit}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n")
                if (lines[0]) ShellState.batteryPercent = parseInt(lines[0]) || 0
                ShellState.batteryCharging = (lines[1] || "").trim() === "Charging"
                ShellState.batteryTimeLeft = (lines[2] || "").trim()
            }
        }
    }

    Process {
        id: volProc
        command: ["sh", "-c", "wpctl get-volume @DEFAULT_AUDIO_SINK@"]
        stdout: StdioCollector {
            onStreamFinished: {
                const m = text.match(/([0-9.]+)/)
                if (m) ShellState.volume = Math.round(parseFloat(m[1]) * 100)
                ShellState.muted = text.indexOf("[MUTED]") !== -1
            }
        }
    }

    Process {
        id: briProc
        command: ["sh", "-c", "brightnessctl -m | cut -d, -f4 | tr -d '%'"]
        stdout: StdioCollector {
            onStreamFinished: {
                const v = parseInt(text.trim())
                if (!isNaN(v)) ShellState.brightness = v
            }
        }
    }

    Process {
        id: sysProc
        command: ["sh", "-c", "awk '/^cpu /{u=$2+$4; t=$2+$4+$5; if(t>0) printf \"%d\\n\", u*100/t}' /proc/stat; awk '/MemTotal/{t=$2} /MemAvailable/{a=$2} END{if(t>0) printf \"%d %d %d\\n\", (t-a)*100/t, (t-a)/1024, t/1024}' /proc/meminfo; nmcli -t -f WIFI g 2>/dev/null || echo unknown; bluetoothctl show 2>/dev/null | awk '/Powered:/{print $2; exit}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n")
                const cpu = parseInt(lines[0])
                if (!isNaN(cpu)) ShellState.cpuPercent = cpu
                const ramParts = (lines[1] || "").trim().split(" ")
                const ramPct = parseInt(ramParts[0])
                const ramUsed = parseInt(ramParts[1])
                const ramTotal = parseInt(ramParts[2])
                if (!isNaN(ramPct)) ShellState.ramPercent = ramPct
                if (!isNaN(ramUsed)) ShellState.ramUsedMb = ramUsed
                if (!isNaN(ramTotal)) ShellState.ramTotalMb = ramTotal
                if (lines[2] === "enabled" || lines[2] === "disabled") {
                    ShellState.wifiEnabled = (lines[2] === "enabled")
                }
                if (lines[3] === "yes" || lines[3] === "no") {
                    ShellState.btEnabled = (lines[3] === "yes")
                }
            }
        }
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: root.refreshSysStats()
    }

    Timer {
        interval: 45000
        running: true
        repeat: true
        onTriggered: root.refreshBattery()
    }

    IpcHandler {
        target: "brightness"
        function up() { root.setBrightness(ShellState.brightness + 5) }
        function down() { root.setBrightness(ShellState.brightness - 5) }
        function set(pct: int) { root.setBrightness(pct) }
    }

    IpcHandler {
        target: "volume"
        function up() { root.setVolume(ShellState.volume + 5) }
        function down() { root.setVolume(ShellState.volume - 5) }
        function set(pct: int) { root.setVolume(pct) }
        function mute() { root.toggleMute() }
    }

    Component.onCompleted: {
        refreshBattery()
        refreshSysStats()
        refreshPanelStats()
    }
}
