pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.I3
import Quickshell.Services.Mpris
import Quickshell.Services.UPower
import Quickshell.Networking

PanelWindow {
    id: bar
    required property var modelData

    screen: modelData
    anchors {
        top: true
    }
    margins {
        top: 4
    }
    exclusiveZone: 30
    color: "transparent"

    property bool expanded: false
    property bool chargeNotifVisible: false
    property bool batteryStateReady: false
    property bool lastOnBattery: true
    property int activePage: 0
    property string activeWindowName: "Desktop"
    property int notifWaiting: 0
    property int liveWifiSignal: -1
    property string liveWifiSsid: ""
    property int cpuUsage: 0
    property real lastCpuIdle: 0
    property real lastCpuTotal: 0
    property int memUsage: 0
    property string memText: "-- / --"
    property int cpuTemp: 0
    property string diskText: "--"
    property string uptimeText: "--"
    property bool btPowered: false
    property string btDevices: ""

    // Smoothly animated dimensions matching ssc2.png -> newbar2.png
    readonly property int targetWidth: expanded ? 645 : (chargeNotifVisible ? Math.max(256, chargeNotifRow.implicitWidth + 28) : 208)
    readonly property int targetHeight: expanded ? 112 : (chargeNotifVisible ? 34 : 28)
    readonly property int targetRadius: expanded ? 22 : (chargeNotifVisible ? 17 : 14)

    implicitWidth: pill.width
    implicitHeight: pill.height

    readonly property MprisPlayer activePlayer: {
        const players = Mpris.players.values;
        if (!players || players.length === 0) return null;
        for (let i = 0; i < players.length; i++) {
            if (players[i].isPlaying) return players[i];
        }
        return players[0];
    }

    readonly property int signalBars: {
        if (liveWifiSignal >= 0) {
            if (liveWifiSignal >= 75) return 4;
            if (liveWifiSignal >= 50) return 3;
            if (liveWifiSignal >= 25) return 2;
            return liveWifiSignal > 0 ? 1 : 0;
        }
        const devs = Networking.devices.values;
        if (!devs) return 0;
        for (let i = 0; i < devs.length; i++) {
            if (devs[i].connected) {
                if (devs[i].type === DeviceType.Wifi && devs[i].networks) {
                    const nets = devs[i].networks.values;
                    for (let j = 0; j < nets.length; j++) {
                        if (nets[j].connected) {
                            const raw = nets[j].signalStrength;
                            const s = raw <= 1.0 ? raw * 100 : raw;
                            if (s >= 75) return 4;
                            if (s >= 50) return 3;
                            if (s >= 25) return 2;
                            return 1;
                        }
                    }
                    return 3;
                }
                return 4;
            }
        }
        return 0;
    }

    readonly property real batteryPct: {
        const dev = UPower.displayDevice;
        if (dev && dev.isPresent) {
            return Math.min(1.0, Math.max(0.05, dev.percentage));
        }
        return 1.0;
    }

    readonly property bool isCharging: {
        const dev = UPower.displayDevice;
        if (!dev || !dev.isPresent) return false;
        return !UPower.onBattery || dev.state === UPowerDeviceState.Charging || dev.state === UPowerDeviceState.FullyCharged;
    }

    readonly property string chargeNotifLabel: {
        const dev = UPower.displayDevice;
        if (dev && dev.isPresent) {
            if (dev.state === UPowerDeviceState.FullyCharged) return "Fully charged";
            if (dev.state === UPowerDeviceState.PendingCharge) return "Plugged in";
        }
        return "Charging";
    }

    readonly property string chargeTimeText: {
        const dev = UPower.displayDevice;
        if (!dev || !dev.isPresent || dev.state !== UPowerDeviceState.Charging) return "";
        const secs = dev.timeToFull;
        if (!secs || secs <= 0) return "";
        const totalMins = Math.round(secs / 60);
        if (totalMins < 1) return "";
        const hrs = Math.floor(totalMins / 60);
        const mins = totalMins % 60;
        return hrs > 0 ? (hrs + "h " + mins + "m") : (mins + "m");
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Process {
        id: winProc
        command: ["sh", "-c", "swaymsg -t get_tree | jq -r '.. | select(.focused? == true) | (.app_id // .window_properties.class // .name) // empty' | head -n1"]
        stdout: SplitParser {
            onRead: data => {
                const name = data ? data.trim() : "";
                bar.activeWindowName = name !== "" ? name : "Desktop";
            }
        }
        Component.onCompleted: running = true
    }

    Process {
        id: notifProc
        command: ["dunstctl", "count", "waiting"]
        stdout: SplitParser {
            onRead: data => {
                const n = parseInt(data);
                if (!isNaN(n)) bar.notifWaiting = n;
            }
        }
        Component.onCompleted: running = true
    }

    Process {
        id: bluetuiProc
        command: ["foot", "--app-id=bluetui-float", "--title=Bluetui", "bluetui"]
    }

    Process {
        id: netMgrProc
        command: ["networkmanager_dmenu"]
    }

    Process {
        id: nmEditorProc
        command: ["nm-connection-editor"]
    }

    Process {
        id: wifiSigProc
        command: ["sh", "-c", "nmcli -t -f IN-USE,SIGNAL,SSID dev wifi | awk -F: '/^\\*/ {print $2\":\"$3; exit}'"]
        stdout: SplitParser {
            onRead: data => {
                if (!data) return;
                const idx = data.indexOf(":");
                if (idx === -1) return;
                const v = parseInt(data.slice(0, idx));
                const ssid = data.slice(idx + 1).trim();
                if (!isNaN(v)) bar.liveWifiSignal = v;
                bar.liveWifiSsid = ssid;
            }
        }
        Component.onCompleted: running = true
    }

    Process {
        id: cpuProc
        command: ["sh", "-c", "head -1 /proc/stat"]
        stdout: SplitParser {
            onRead: data => {
                if (!data) return;
                const parts = data.trim().split(/\s+/);
                const user = parseInt(parts[1]) || 0;
                const nice = parseInt(parts[2]) || 0;
                const system = parseInt(parts[3]) || 0;
                const idle = parseInt(parts[4]) || 0;
                const iowait = parseInt(parts[5]) || 0;
                const irq = parseInt(parts[6]) || 0;
                const softirq = parseInt(parts[7]) || 0;
                const total = user + nice + system + idle + iowait + irq + softirq;
                const idleTime = idle + iowait;
                if (bar.lastCpuTotal > 0) {
                    const totalDiff = total - bar.lastCpuTotal;
                    const idleDiff = idleTime - bar.lastCpuIdle;
                    if (totalDiff > 0) {
                        bar.cpuUsage = Math.round(100 * (totalDiff - idleDiff) / totalDiff);
                    }
                }
                bar.lastCpuTotal = total;
                bar.lastCpuIdle = idleTime;
            }
        }
        Component.onCompleted: running = true
    }

    Process {
        id: memProc
        command: ["sh", "-c", "free -m | awk '/Mem:/ {printf \"%d|%.1f/%.1fG\", ($3*100)/$2, $3/1024, $2/1024}'"]
        stdout: SplitParser {
            onRead: data => {
                if (!data) return;
                const parts = data.trim().split("|");
                if (parts.length < 2) return;
                const pct = parseInt(parts[0]);
                if (!isNaN(pct)) bar.memUsage = pct;
                bar.memText = parts[1];
            }
        }
        Component.onCompleted: running = true
    }

    Process {
        id: btProc
        command: ["sh", "-c", "pow=$(bluetoothctl show 2>/dev/null | awk '/Powered:/ {print $2; exit}'); bat=$(upower -d 2>/dev/null | awk '/^[[:space:]]*model:/{sub(/^[[:space:]]*model:[[:space:]]*/,\"\"); m=$0} /^[[:space:]]*percentage:/{p=$2} /^$/{if(m!=\"\"&&p!=\"\") print m\"=\"p; m=\"\"; p=\"\"} END{if(m!=\"\"&&p!=\"\") print m\"=\"p}'); devs=$({ bluetoothctl devices Connected 2>/dev/null | sed 's/^Device [^ ]* //'; pactl list sinks 2>/dev/null | awk '/^[[:space:]]*Description:/{sub(/^[[:space:]]*Description:[[:space:]]*/,\"\"); d=$0} /api\\.bluez5\\.connection = \"connected\"/{if(d!=\"\") print d}'; } | awk -v b=\"$bat\" 'BEGIN{n=split(b,lines,\"\\n\"); for(i=1;i<=n;i++){idx=index(lines[i],\"=\"); if(idx>0) map[substr(lines[i],1,idx-1)]=substr(lines[i],idx+1)}} NF && !seen[$0]++{ if($0 in map) printf \"%s (%s)\\n\", $0, map[$0]; else print $0 }' | paste -sd ', ' -); echo \"${pow:-no}|${devs}\""]
        stdout: SplitParser {
            onRead: data => {
                if (!data) return;
                const idx = data.indexOf("|");
                if (idx === -1) return;
                bar.btPowered = data.slice(0, idx).trim() === "yes";
                bar.btDevices = data.slice(idx + 1).trim();
            }
        }
        Component.onCompleted: running = true
    }

    Process {
        id: sysExtraProc
        command: ["sh", "-c", "temp=0; for z in /sys/class/thermal/thermal_zone*; do t=$(cat \"$z/type\" 2>/dev/null); if [ \"$t\" = \"x86_pkg_temp\" ] || [ \"$t\" = \"TCPU\" ]; then temp=$(awk '{printf \"%d\", $1/1000}' \"$z/temp\" 2>/dev/null); break; fi; done; disk=$(df -h / | awk 'NR==2 {print $5}'); up=$(uptime -p | sed 's/^up //; s/ hours\\?/h/; s/ minutes\\?/m/; s/,//g'); echo \"$temp|$disk|$up\""]
        stdout: SplitParser {
            onRead: data => {
                if (!data) return;
                const parts = data.trim().split("|");
                if (parts.length < 3) return;
                const t = parseInt(parts[0]);
                if (!isNaN(t)) bar.cpuTemp = t;
                bar.diskText = parts[1].trim();
                bar.uptimeText = parts[2].trim();
            }
        }
        Component.onCompleted: running = true
    }

    Connections {
        target: I3
        function onFocusedWorkspaceChanged() {
            winProc.running = true;
        }
    }

    Connections {
        target: UPower
        function onOnBatteryChanged() {
            const onBat = UPower.onBattery;
            if (!bar.batteryStateReady) {
                bar.lastOnBattery = onBat;
                return;
            }
            if (bar.lastOnBattery && !onBat) {
                bar.chargeNotifVisible = true;
                chargeNotifTimer.restart();
            } else if (!bar.lastOnBattery && onBat) {
                chargeNotifTimer.stop();
                bar.chargeNotifVisible = false;
            }
            bar.lastOnBattery = onBat;
        }
    }

    Timer {
        id: batteryReadyTimer
        interval: 1500
        running: true
        repeat: false
        onTriggered: {
            bar.lastOnBattery = UPower.onBattery;
            bar.batteryStateReady = true;
        }
    }

    Timer {
        id: chargeNotifTimer
        interval: 3500
        repeat: false
        onTriggered: bar.chargeNotifVisible = false
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: {
            winProc.running = true;
            notifProc.running = true;
            wifiSigProc.running = true;
            cpuProc.running = true;
            if (bar.expanded) {
                memProc.running = true;
                btProc.running = true;
                sysExtraProc.running = true;
            }
        }
    }

    Timer {
        id: collapseTimer
        interval: 120
        repeat: false
        onTriggered: {
            if (!pillHover.hovered) {
                bar.expanded = false;
                bar.activePage = 0;
            }
        }
    }

    IpcHandler {
        target: "bar"
        enabled: bar.modelData ? bar.modelData.name === "eDP-1" : true

        function expand(page: int) {
            collapseTimer.stop();
            bar.activePage = page;
            bar.expanded = true;
            memProc.running = true;
            btProc.running = true;
            sysExtraProc.running = true;
        }

        function collapse() {
            bar.expanded = false;
            bar.activePage = 0;
        }

        function toggle() {
            if (bar.expanded) {
                collapse();
            } else {
                expand(0);
            }
        }
    }

    Rectangle {
        id: pill
        width: bar.targetWidth
        height: bar.targetHeight
        radius: bar.targetRadius
        color: Theme.bgBar
        border.color: (bar.chargeNotifVisible && !bar.expanded) ? "#88a6e3a1" : "transparent"
        border.width: (bar.chargeNotifVisible && !bar.expanded) ? 1 : 0
        clip: true

        Behavior on border.color {
            ColorAnimation { duration: 220 }
        }

        Behavior on width {
            NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
        }
        Behavior on height {
            NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
        }
        Behavior on radius {
            NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
        }

        HoverHandler {
            id: pillHover
            onHoveredChanged: {
                if (hovered) {
                    collapseTimer.stop();
                    bar.expanded = true;
                    memProc.running = true;
                    btProc.running = true;
                    sysExtraProc.running = true;
                } else {
                    collapseTimer.restart();
                }
            }
        }

        // === COLLAPSED LAYOUT (ssc2.png) ===
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 12
            opacity: (!bar.expanded && !bar.chargeNotifVisible) ? 1.0 : 0.0
            visible: opacity > 0.01

            Behavior on opacity {
                NumberAnimation { duration: 150 }
            }

            // Left: 5 vertical workspace pills
            WorkspaceDots {}

            // Center: HH:mm
            Text {
                Layout.alignment: Qt.AlignVCenter
                text: Qt.formatDateTime(clock.date, "HH:mm")
                font.family: Theme.fontUi
                font.pixelSize: 14
                font.weight: Font.Bold
                color: Theme.textPrimary
            }

            // Right: Signal bars + Battery pill
            RowLayout {
                Layout.alignment: Qt.AlignVCenter
                spacing: 7

                SignalIndicator { bars: bar.signalBars }
                BatteryIndicator { pct: bar.batteryPct; charging: bar.isCharging }
            }
        }

        // === CHARGING NOTIFICATION PILL ===
        RowLayout {
            id: chargeNotifRow
            anchors.centerIn: parent
            spacing: 9
            opacity: (!bar.expanded && bar.chargeNotifVisible) ? 1.0 : 0.0
            visible: opacity > 0.01

            Behavior on opacity {
                NumberAnimation { duration: 180 }
            }

            Rectangle {
                Layout.alignment: Qt.AlignVCenter
                width: 22
                height: 22
                radius: 11
                color: "#28a6e3a1"

                Text {
                    id: chargeNotifIcon
                    anchors.centerIn: parent
                    text: "󰂄"
                    font.family: Theme.fontIcon
                    font.pixelSize: 13
                    color: Theme.statusGreen

                    SequentialAnimation on opacity {
                        running: bar.chargeNotifVisible && !bar.expanded
                        loops: Animation.Infinite
                        NumberAnimation { from: 1.0; to: 0.45; duration: 600; easing.type: Easing.InOutSine }
                        NumberAnimation { from: 0.45; to: 1.0; duration: 600; easing.type: Easing.InOutSine }
                    }
                }
            }

            Text {
                Layout.alignment: Qt.AlignVCenter
                text: bar.chargeNotifLabel
                font.family: Theme.fontUi
                font.pixelSize: 13
                font.weight: Font.Bold
                color: Theme.textPrimary
            }

            Text {
                Layout.alignment: Qt.AlignVCenter
                visible: bar.chargeTimeText !== ""
                text: "• " + bar.chargeTimeText
                font.family: Theme.fontUi
                font.pixelSize: 11
                font.weight: Font.Medium
                color: Theme.textSecondary
            }

            RowLayout {
                Layout.alignment: Qt.AlignVCenter
                spacing: 5

                Text {
                    text: Math.round(bar.batteryPct * 100) + "%"
                    font.family: Theme.fontUi
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    color: Theme.statusGreen
                }

                BatteryIndicator { pct: bar.batteryPct; charging: true }
            }
        }

        // === EXPANDED HOVER LAYOUT (2 sliding pages) ===
        Item {
            id: expandedArea
            anchors.fill: parent
            anchors.leftMargin: 22
            anchors.rightMargin: 22
            anchors.topMargin: 10
            anchors.bottomMargin: 16
            clip: true
            opacity: bar.expanded ? 1.0 : 0.0
            visible: opacity > 0.01

            Behavior on opacity {
                NumberAnimation { duration: 200 }
            }

            MouseArea {
                anchors.fill: parent
                z: -1
                acceptedButtons: Qt.NoButton
                onWheel: wheel => {
                    const dx = wheel.angleDelta.x !== 0 ? wheel.angleDelta.x : wheel.pixelDelta.x;
                    const dy = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.pixelDelta.y;
                    if (dy < 0 || dx < 0) {
                        bar.activePage = 1;
                    } else if (dy > 0 || dx > 0) {
                        bar.activePage = 0;
                    }
                    wheel.accepted = true;
                }
            }

            Row {
                id: pageTrack
                x: -bar.activePage * expandedArea.width
                height: expandedArea.height

                Behavior on x {
                    NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
                }

                // --- PAGE 1: Main Bar (Workspaces, Clock/Media, Notifs/Net/Battery) ---
                Item {
                    width: expandedArea.width
                    height: expandedArea.height

            // Left Column: Active Window ("Desktop") + Workspace Dots
            ColumnLayout {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                RowLayout {
                    spacing: 6

                    Rectangle {
                        width: 5
                        height: 5
                        radius: 2.5
                        color: Theme.mintMid
                    }

                    Text {
                        Layout.maximumWidth: 135
                        elide: Text.ElideRight
                        text: bar.activeWindowName
                        font.family: Theme.fontUi
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: Theme.textPrimary
                    }
                }

                WorkspaceDots {}
            }

            // Center Column: Elevated Time/Date Pill + Media Player Card
            ColumnLayout {
                anchors.centerIn: parent
                spacing: 8

                // Elevated Time + Date Pill
                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    implicitWidth: clockRow.implicitWidth + 24
                    implicitHeight: 28
                    radius: 10
                    color: Theme.bgClockPill
                    border.color: Theme.borderSubtle
                    border.width: 1

                    RowLayout {
                        id: clockRow
                        anchors.centerIn: parent
                        spacing: 8

                        Text {
                            text: Qt.formatDateTime(clock.date, "HH:mm")
                            font.family: Theme.fontUi
                            font.pixelSize: 16
                            font.weight: Font.Bold
                            color: Theme.textPrimary
                        }

                        Text {
                            text: Qt.formatDateTime(clock.date, "ddd, MMM d")
                            font.family: Theme.fontUi
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            color: Theme.textSecondary
                        }
                    }
                }

                // Media Player Card
                Rectangle {
                    Layout.alignment: Qt.AlignHCenter
                    implicitWidth: 238
                    implicitHeight: 44
                    radius: 13
                    color: Theme.bgCard
                    border.color: Theme.borderSubtle
                    border.width: 1

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mouse => {
                            if (!bar.activePlayer) return;
                            if (mouse.button === Qt.RightButton && bar.activePlayer.canGoNext) {
                                bar.activePlayer.next();
                            } else if (bar.activePlayer.canTogglePlaying) {
                                bar.activePlayer.togglePlaying();
                            }
                        }
                        onWheel: wheel => {
                            if (!bar.activePlayer) return;
                            if (wheel.angleDelta.y > 0 && bar.activePlayer.canGoNext) {
                                bar.activePlayer.next();
                            } else if (wheel.angleDelta.y < 0 && bar.activePlayer.canGoPrevious) {
                                bar.activePlayer.previous();
                            }
                        }
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 6
                        anchors.rightMargin: 12
                        spacing: 10

                        // Album art
                        Rectangle {
                            implicitWidth: 32
                            implicitHeight: 32
                            radius: 8
                            color: Theme.bgClockPill
                            clip: true

                            Image {
                                anchors.fill: parent
                                source: bar.activePlayer ? bar.activePlayer.trackArtUrl : ""
                                fillMode: Image.PreserveAspectCrop
                                visible: status === Image.Ready
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: !bar.activePlayer || bar.activePlayer.trackArtUrl === ""
                                text: "󰎈"
                                font.family: Theme.fontIcon
                                font.pixelSize: 14
                                color: Theme.mintBright
                            }
                        }

                        // Track & Artist
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            Text {
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                                text: bar.activePlayer ? (bar.activePlayer.trackTitle || "Nothing playing") : "Nothing playing"
                                font.family: Theme.fontUi
                                font.pixelSize: 13
                                font.weight: Font.Bold
                                color: Theme.textPrimary
                            }

                            Text {
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                                text: bar.activePlayer ? (bar.activePlayer.trackArtist || bar.activePlayer.identity || "No media") : "MPRIS idle"
                                font.family: Theme.fontUi
                                font.pixelSize: 11
                                font.weight: Font.Medium
                                color: Theme.textSecondary
                            }
                        }

                        // Dotted progress / visualizer strip
                        RowLayout {
                            spacing: 3
                            Repeater {
                                model: 10
                                delegate: Rectangle {
                                    required property int index
                                    readonly property real progress: (bar.activePlayer && bar.activePlayer.lengthSupported && bar.activePlayer.length > 0)
                                        ? Math.min(1, Math.max(0, bar.activePlayer.position / bar.activePlayer.length))
                                        : 0
                                    readonly property bool filled: (index / 10.0) <= progress && bar.activePlayer !== null
                                    width: 2.5
                                    height: 2.5
                                    radius: 1.25
                                    color: filled ? Theme.mintBright : Theme.mintDim
                                }
                            }
                        }
                    }
                }
            }

            // Right Column: Notification Status + Bell + Signal Bars + Battery
            ColumnLayout {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                RowLayout {
                    Layout.alignment: Qt.AlignRight
                    spacing: 6

                    Text {
                        text: bar.notifWaiting > 0 ? (bar.notifWaiting + " unread") : "All caught up"
                        font.family: Theme.fontUi
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        color: Theme.textPrimary
                    }

                    Text {
                        text: "󰂚"
                        font.family: Theme.fontIcon
                        font.pixelSize: 14
                        color: Theme.mintBright
                    }
                }

                RowLayout {
                    Layout.alignment: Qt.AlignRight
                    spacing: 8

                    Item {
                        implicitWidth: netExpRow.implicitWidth
                        implicitHeight: 18

                        RowLayout {
                            id: netExpRow
                            anchors.centerIn: parent
                            spacing: 6

                            Text {
                                Layout.maximumWidth: 95
                                elide: Text.ElideRight
                                text: bar.liveWifiSsid !== "" ? bar.liveWifiSsid : "Offline"
                                font.family: Theme.fontUi
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                color: bar.liveWifiSsid !== "" ? Theme.textSecondary : Theme.mintMid
                            }

                            SignalIndicator {
                                bars: bar.signalBars
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -4
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: mouse => {
                                if (mouse.button === Qt.RightButton) {
                                    nmEditorProc.running = true;
                                } else {
                                    netMgrProc.running = true;
                                }
                            }
                        }
                    }

                    RowLayout {
                        spacing: 5
                        Text {
                            text: Math.round(bar.batteryPct * 100) + "%"
                            font.family: Theme.fontUi
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            color: bar.isCharging ? Theme.statusGreen : Theme.textSecondary
                        }
                        BatteryIndicator { pct: bar.batteryPct; charging: bar.isCharging }
                    }
                }
            }
                }

                // --- PAGE 2: Bluetooth + CPU / RAM + System Info ---
                RowLayout {
                    width: expandedArea.width
                    height: expandedArea.height
                    spacing: 12

                    // Card 1: Bluetooth Connected Devices
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 205
                        Layout.fillHeight: true
                        radius: 14
                        color: Theme.bgCard
                        border.color: Theme.borderSubtle
                        border.width: 1

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: bluetuiProc.running = true
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 11
                            spacing: 6

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 7

                                Text {
                                    text: bar.btPowered ? "󰂯" : "󰂲"
                                    font.family: Theme.fontIcon
                                    font.pixelSize: 15
                                    color: bar.btPowered ? Theme.mintBright : Theme.mintMid
                                }

                                Text {
                                    text: "Bluetooth"
                                    font.family: Theme.fontUi
                                    font.pixelSize: 13
                                    font.weight: Font.Bold
                                    color: Theme.textPrimary
                                }

                                Item { Layout.fillWidth: true }

                                Rectangle {
                                    implicitWidth: btBadge.implicitWidth + 12
                                    implicitHeight: 18
                                    radius: 9
                                    color: bar.btPowered ? Theme.mintDim : Theme.bgClockPill

                                    Text {
                                        id: btBadge
                                        anchors.centerIn: parent
                                        text: bar.btPowered ? (bar.btDevices !== "" ? "Connected" : "On") : "Off"
                                        font.family: Theme.fontUi
                                        font.pixelSize: 10
                                        font.weight: Font.DemiBold
                                        color: bar.btDevices !== "" ? Theme.statusGreen : Theme.textSecondary
                                    }
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                                text: !bar.btPowered ? "Bluetooth is off" : (bar.btDevices !== "" ? bar.btDevices : "No device connected")
                                font.family: Theme.fontUi
                                font.pixelSize: 12
                                font.weight: Font.Medium
                                color: bar.btDevices !== "" ? Theme.textPrimary : Theme.textSecondary
                            }

                            Text {
                                text: "Click to open Bluetui"
                                font.family: Theme.fontUi
                                font.pixelSize: 10
                                color: Theme.mintMid
                            }
                        }
                    }

                    // Card 2: CPU & RAM Usage
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 215
                        Layout.fillHeight: true
                        radius: 14
                        color: Theme.bgCard
                        border.color: Theme.borderSubtle
                        border.width: 1

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 11
                            spacing: 9

                            // CPU Row
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 6

                                    Text {
                                        text: "󰍛"
                                        font.family: Theme.fontIcon
                                        font.pixelSize: 13
                                        color: Theme.mintBright
                                    }
                                    Text {
                                        text: "CPU"
                                        font.family: Theme.fontUi
                                        font.pixelSize: 12
                                        font.weight: Font.DemiBold
                                        color: Theme.textPrimary
                                    }
                                    Item { Layout.fillWidth: true }
                                    Text {
                                        text: bar.cpuUsage + "%"
                                        font.family: Theme.fontUi
                                        font.pixelSize: 12
                                        font.weight: Font.Bold
                                        color: bar.cpuUsage >= 80 ? "#f38ba8" : Theme.textPrimary
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    height: 5
                                    radius: 2.5
                                    color: Theme.mintDim
                                    clip: true

                                    Rectangle {
                                        anchors.left: parent.left
                                        anchors.top: parent.top
                                        anchors.bottom: parent.bottom
                                        width: Math.max(4, parent.width * Math.min(1, bar.cpuUsage / 100.0))
                                        radius: 2.5
                                        color: bar.cpuUsage >= 80 ? "#f38ba8" : Theme.mintBright
                                        Behavior on width { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                                    }
                                }
                            }

                            // RAM Row
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 6

                                    Text {
                                        text: "󰾆"
                                        font.family: Theme.fontIcon
                                        font.pixelSize: 13
                                        color: Theme.statusGreen
                                    }
                                    Text {
                                        text: "RAM"
                                        font.family: Theme.fontUi
                                        font.pixelSize: 12
                                        font.weight: Font.DemiBold
                                        color: Theme.textPrimary
                                    }
                                    Item { Layout.fillWidth: true }
                                    Text {
                                        text: bar.memText + " (" + bar.memUsage + "%)"
                                        font.family: Theme.fontUi
                                        font.pixelSize: 11
                                        font.weight: Font.Bold
                                        color: bar.memUsage >= 85 ? "#f38ba8" : Theme.textSecondary
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    height: 5
                                    radius: 2.5
                                    color: Theme.mintDim
                                    clip: true

                                    Rectangle {
                                        anchors.left: parent.left
                                        anchors.top: parent.top
                                        anchors.bottom: parent.bottom
                                        width: Math.max(4, parent.width * Math.min(1, bar.memUsage / 100.0))
                                        radius: 2.5
                                        color: bar.memUsage >= 85 ? "#f38ba8" : Theme.statusGreen
                                        Behavior on width { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                                    }
                                }
                            }
                        }
                    }

                    // Card 3: Temp, Disk & Uptime
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 155
                        Layout.fillHeight: true
                        radius: 14
                        color: Theme.bgCard
                        border.color: Theme.borderSubtle
                        border.width: 1

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 11
                            spacing: 6

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                Text {
                                    text: "󰔏"
                                    font.family: Theme.fontIcon
                                    font.pixelSize: 13
                                    color: bar.cpuTemp >= 80 ? "#f38ba8" : Theme.mintBright
                                }
                                Text {
                                    text: "Temp"
                                    font.family: Theme.fontUi
                                    font.pixelSize: 12
                                    color: Theme.textSecondary
                                }
                                Item { Layout.fillWidth: true }
                                Text {
                                    text: bar.cpuTemp > 0 ? (bar.cpuTemp + "°C") : "--"
                                    font.family: Theme.fontUi
                                    font.pixelSize: 12
                                    font.weight: Font.Bold
                                    color: Theme.textPrimary
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                Text {
                                    text: "󰋊"
                                    font.family: Theme.fontIcon
                                    font.pixelSize: 13
                                    color: Theme.statusGreen
                                }
                                Text {
                                    text: "Disk"
                                    font.family: Theme.fontUi
                                    font.pixelSize: 12
                                    color: Theme.textSecondary
                                }
                                Item { Layout.fillWidth: true }
                                Text {
                                    text: bar.diskText
                                    font.family: Theme.fontUi
                                    font.pixelSize: 12
                                    font.weight: Font.Bold
                                    color: Theme.textPrimary
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                Text {
                                    text: "󰅐"
                                    font.family: Theme.fontIcon
                                    font.pixelSize: 13
                                    color: Theme.mintMid
                                }
                                Text {
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                    horizontalAlignment: Text.AlignRight
                                    text: bar.uptimeText
                                    font.family: Theme.fontUi
                                    font.pixelSize: 11
                                    font.weight: Font.Medium
                                    color: Theme.textSecondary
                                }
                            }
                        }
                    }
                }
            }
        }

        // Page indicator dots at bottom center when expanded
        RowLayout {
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 5
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 6
            opacity: bar.expanded ? 1.0 : 0.0
            visible: opacity > 0.01

            Behavior on opacity { NumberAnimation { duration: 180 } }

            Repeater {
                model: 2
                delegate: Rectangle {
                    required property int index
                    width: bar.activePage === index ? 16 : 6
                    height: 4
                    radius: 2
                    color: bar.activePage === index ? Theme.mintBright : Theme.mintDim

                    Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                    Behavior on color { ColorAnimation { duration: 150 } }

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -4
                        cursorShape: Qt.PointingHandCursor
                        onClicked: bar.activePage = index
                    }
                }
            }
        }
    }

    // Reusable 5-pill workspace indicator (ssc2.png style)
    component WorkspaceDots: RowLayout {
        spacing: 5
        Layout.alignment: Qt.AlignVCenter

        Repeater {
            model: 5

            delegate: Rectangle {
                id: dot
                required property int index
                readonly property int wsNum: index + 1
                readonly property var wsObj: {
                    const list = I3.workspaces.values;
                    if (!list) return null;
                    for (let i = 0; i < list.length; i++) {
                        if (list[i].num === wsNum) return list[i];
                    }
                    return null;
                }
                readonly property bool isFocused: wsObj ? wsObj.focused : false
                readonly property bool isOccupied: wsObj !== null

                Layout.alignment: Qt.AlignVCenter
                width: isFocused ? 16 : 6
                height: 6
                radius: 3
                color: isFocused ? Theme.wsActive : (isOccupied ? Theme.wsOccupied : Theme.wsEmpty)

                Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                Behavior on color { ColorAnimation { duration: 160 } }

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -3
                    cursorShape: Qt.PointingHandCursor
                    onClicked: I3.dispatch("workspace number " + dot.wsNum)
                }
            }
        }
    }

    // Reusable 4-bar ascending signal indicator
    component SignalIndicator: RowLayout {
        id: sig
        property int bars: 4
        spacing: 2
        Layout.alignment: Qt.AlignVCenter

        Repeater {
            model: 4
            delegate: Rectangle {
                required property int index
                Layout.alignment: Qt.AlignBottom
                width: 2.5
                height: 4 + index * 3
                radius: 1.25
                color: (index < sig.bars) ? Theme.statusGreen : Theme.mintDim
            }
        }
    }

    // Reusable horizontal battery pill
    component BatteryIndicator: RowLayout {
        id: bat
        property real pct: 1.0
        property bool charging: false
        spacing: 1.5
        Layout.alignment: Qt.AlignVCenter

        Rectangle {
            width: 22
            height: 11
            radius: 3.5
            color: Theme.mintDim
            clip: true

            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: Math.max(4, parent.width * bat.pct)
                radius: 3.5
                color: Theme.statusGreen

                Behavior on width {
                    NumberAnimation { duration: 240; easing.type: Easing.OutCubic }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: bat.charging
                text: "󱐋"
                font.family: Theme.fontIcon
                font.pixelSize: 9
                font.weight: Font.Bold
                color: bat.pct >= 0.5 ? Theme.bgBar : Theme.statusGreen
            }
        }

        Rectangle {
            width: 2
            height: 5
            radius: 1
            color: bat.charging ? Theme.statusGreen : Theme.mintMid
        }
    }
}
