import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    property real cpuUsage: 0.22
    property real ramUsage: 0.45
    property real diskUsage: 0.52
    property real tempNorm: 0.48
    property int tempCelsius: 48

    property string uptimeText: "0m"
    property string weatherCond: "Clear"
    property string weatherHumidity: "--%"
    property string wallpaperPath: ""

    property real _prevTotal: 0
    property real _prevIdle: 0

    // Poll CPU, RAM, Disk, Temp, Uptime every 3s
    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!statsProc.running)
                statsProc.running = true;
        }
    }

    Process {
        id: statsProc
        command: [
            "sh", "-c",
            "head -n1 /proc/stat; " +
            "awk '/MemTotal|MemAvailable/ {print $1, $2}' /proc/meminfo; " +
            "df -P / | awk 'NR==2 {print $5}'; " +
            "cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null || echo 45000; " +
            "uptime -p | sed 's/^up //'"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.trim().split("\n");
                if (lines.length < 5) return;

                // 1. CPU
                const cpuParts = lines[0].trim().split(/\s+/);
                if (cpuParts.length >= 5) {
                    const user = Number(cpuParts[1]);
                    const nice = Number(cpuParts[2]);
                    const sys = Number(cpuParts[3]);
                    const idle = Number(cpuParts[4]);
                    const iowait = cpuParts.length > 5 ? Number(cpuParts[5]) : 0;
                    const total = user + nice + sys + idle + iowait;
                    if (root._prevTotal > 0 && total > root._prevTotal) {
                        const dt = total - root._prevTotal;
                        const di = (idle + iowait) - root._prevIdle;
                        root.cpuUsage = Math.max(0.03, Math.min(1.0, (dt - di) / dt));
                    }
                    root._prevTotal = total;
                    root._prevIdle = idle + iowait;
                }

                // 2. RAM
                let memTotal = 1, memAvail = 1;
                for (let i = 1; i < lines.length; i++) {
                    if (lines[i].startsWith("MemTotal:")) memTotal = Number(lines[i].split(/\s+/)[1]);
                    if (lines[i].startsWith("MemAvailable:")) memAvail = Number(lines[i].split(/\s+/)[1]);
                }
                if (memTotal > 0) {
                    root.ramUsage = Math.max(0.03, Math.min(1.0, (memTotal - memAvail) / memTotal));
                }

                // 3. Disk & Temp & Uptime (from tail of output)
                const diskLine = lines[lines.length - 3] || "50%";
                const diskPct = parseInt(diskLine.replace("%", ""), 10);
                if (!isNaN(diskPct)) {
                    root.diskUsage = Math.max(0.03, Math.min(1.0, diskPct / 100.0));
                }

                const tempMilli = parseInt(lines[lines.length - 2], 10);
                if (!isNaN(tempMilli)) {
                    root.tempCelsius = Math.round(tempMilli / 1000);
                    root.tempNorm = Math.max(0.05, Math.min(1.0, root.tempCelsius / 100.0));
                }

                const up = lines[lines.length - 1];
                if (up) root.uptimeText = up;
            }
        }
    }

    Process {
        id: wallpaperProc
        running: true
        command: [
            "sh", "-c",
            "wp=$(awk -F'=' '/^wallpaper[[:space:]]*=/{gsub(/^[[:space:]]+|[[:space:]]+$/, \"\", $2); print $2; exit}' \"$HOME/.config/waypaper/config.ini\" 2>/dev/null); " +
            "wp=\"${wp/#\\~/$HOME}\"; " +
            "if [ -n \"$wp\" ] && [ -f \"$wp\" ]; then echo \"$wp\"; fi"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const p = text.trim();
                if (p) root.wallpaperPath = "file://" + p;
            }
        }
    }

    // Fetch weather once on start (and every 15m)
    Timer {
        interval: 900000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!weatherProc.running)
                weatherProc.running = true;
        }
    }

    Process {
        id: weatherProc
        command: ["sh", "-c", "curl -sf --max-time 4 'https://wttr.in/?format=%C|%h' || true"]
        stdout: StdioCollector {
            onStreamFinished: {
                const out = text.trim();
                if (!out || !out.includes("|")) return;
                const parts = out.split("|");
                if (parts[0]) root.weatherCond = parts[0].trim();
                if (parts[1]) root.weatherHumidity = parts[1].trim();
            }
        }
    }
}
