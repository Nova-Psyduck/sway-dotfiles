pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import Quickshell.Wayland
import Quickshell.Networking

WlSessionLockSurface {
    id: root

    required property WlSessionLock sessionLock
    required property LockContext context

    color: "#090b10"

    property string wallpaperPath: "file://" + Quickshell.env("HOME") + "/Projects/Berserk/wallhaven-gw1mxd.png"
    property string avatarPath: ""
    readonly property string userName: Quickshell.env("USER") || "User"

    readonly property var battery: UPower.displayDevice
    readonly property bool hasBattery: battery && battery.isLaptopBattery && battery.ready
    readonly property int batteryPct: hasBattery ? Math.round(battery.percentage * 100) : 100
    readonly property bool isCharging: hasBattery && (battery.state === UPowerDeviceState.Charging || battery.state === UPowerDeviceState.FullyCharged)

    readonly property bool wifiConnected: {
        const devs = Networking.devices.values;
        if (!devs) return false;
        for (let i = 0; i < devs.length; i++) {
            if (devs[i].connected) return true;
        }
        return false;
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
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

    Process {
        id: avatarProc
        running: true
        command: [
            "sh", "-c",
            "for f in \"$HOME/.face\" \"$HOME/.face.icon\"; do [ -f \"$f\" ] && echo \"$f\" && break; done"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const p = text.trim();
                if (p) root.avatarPath = "file://" + p;
            }
        }
    }

    Process {
        id: powerProc
    }

    // Fallback macOS-like deep gradient
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#141d2e" }
            GradientStop { position: 0.55; color: "#0f1726" }
            GradientStop { position: 1.0; color: "#080c14" }
        }
    }

    // Live wallpaper background
    Image {
        anchors.fill: parent
        source: root.wallpaperPath
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: status === Image.Ready
    }

    // Subtle top/bottom vignette for crisp macOS white typography
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#55000000" }
            GradientStop { position: 0.35; color: "#18000000" }
            GradientStop { position: 0.7; color: "#28000000" }
            GradientStop { position: 1.0; color: "#77000000" }
        }
    }

    // Top-right macOS Menu Bar Status (Battery %, Wi-Fi, US)
    RowLayout {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 12
        anchors.rightMargin: 20
        spacing: 14

        Text {
            text: "US"
            font.family: "Inter"
            font.pixelSize: 12
            font.weight: Font.DemiBold
            color: "#e6ffffff"
        }

        Text {
            text: root.wifiConnected ? "󰤨" : "󰤭"
            font.family: "Iosevka Nerd Font"
            font.pixelSize: 14
            color: root.wifiConnected ? "#f2ffffff" : "#80ffffff"
        }

        RowLayout {
            spacing: 5
            visible: root.hasBattery

            Text {
                text: root.batteryPct + "%"
                font.family: "Inter"
                font.pixelSize: 12
                font.weight: Font.Medium
                color: "#e6ffffff"
            }

            Text {
                text: root.isCharging ? "󰂄" : (root.batteryPct > 80 ? "󰁹" : (root.batteryPct > 50 ? "󰁿" : (root.batteryPct > 20 ? "󰁼" : "󰁺")))
                font.family: "Iosevka Nerd Font"
                font.pixelSize: 15
                color: root.isCharging ? "#a6e3a1" : "#f2ffffff"
            }
        }
    }

    // Upper-Center macOS Sonoma/Sequoia Lock Screen Clock
    ColumnLayout {
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: Math.max(56, parent.height * 0.085)
        spacing: -4

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDateTime(clock.date, "dddd, MMMM d")
            font.family: "Inter Display"
            font.pixelSize: 22
            font.weight: Font.DemiBold
            color: "#e8ffffff"
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDateTime(clock.date, "HH:mm")
            font.family: "Inter Display"
            font.pixelSize: 96
            font.weight: Font.Bold
            font.letterSpacing: -2
            color: "#f2ffffff"
        }
    }

    // Bottom-Center MacBook Pro User Avatar + Password Pill
    ColumnLayout {
        id: loginColumn
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: Math.max(54, parent.height * 0.08)
        spacing: 12

        // Circular User Avatar
        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: 78
            implicitHeight: 78
            radius: 39
            color: "#44ffffff"
            border.color: "#55ffffff"
            border.width: 1.5
            clip: true

            Image {
                anchors.fill: parent
                source: root.avatarPath
                fillMode: Image.PreserveAspectCrop
                visible: root.avatarPath !== "" && status === Image.Ready
            }

            Text {
                anchors.centerIn: parent
                visible: root.avatarPath === ""
                text: root.userName.slice(0, 1).toUpperCase()
                font.family: "Inter Display"
                font.pixelSize: 32
                font.weight: Font.DemiBold
                color: "#f5ffffff"
            }
        }

        // Username
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: root.userName
            font.family: "Inter"
            font.pixelSize: 17
            font.weight: Font.DemiBold
            color: "#f5ffffff"
        }

        // Frosted-glass macOS Password Pill with shake on error
        Item {
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: 214
            implicitHeight: 34

            Rectangle {
                id: pwdPill
                width: 214
                height: 34
                radius: 17
                color: "#42ffffff"
                border.color: root.context.isError ? "#ccf38ba8" : "#55ffffff"
                border.width: 1

                SequentialAnimation {
                    id: shakeAnim
                    NumberAnimation { target: pwdPill; property: "x"; to: -10; duration: 45 }
                    NumberAnimation { target: pwdPill; property: "x"; to: 10; duration: 45 }
                    NumberAnimation { target: pwdPill; property: "x"; to: -7; duration: 45 }
                    NumberAnimation { target: pwdPill; property: "x"; to: 7; duration: 45 }
                    NumberAnimation { target: pwdPill; property: "x"; to: 0; duration: 45 }
                }

                Connections {
                    target: root.context
                    function onFailed() {
                        shakeAnim.restart();
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 6
                    spacing: 6

                    TextInput {
                        id: pwdInput
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        echoMode: TextInput.Password
                        passwordCharacter: "•"
                        font.family: "Inter"
                        font.pixelSize: 13
                        color: "#ffffff"
                        selectionColor: "#88b4befe"
                        focus: true
                        enabled: !root.context.authenticating
                        text: root.context.currentText

                        onTextChanged: {
                            if (root.context.currentText !== text) {
                                root.context.currentText = text;
                            }
                        }

                        Keys.onReturnPressed: root.context.submit()
                        Keys.onEnterPressed: root.context.submit()

                        Text {
                            anchors.fill: parent
                            verticalAlignment: Text.AlignVCenter
                            text: root.context.authenticating ? "Unlocking..." : "Enter Password"
                            font.family: "Inter"
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            color: "#b8ffffff"
                            visible: pwdInput.text.length === 0
                        }
                    }

                    // Circular submit arrow button (appears when typing, like macOS)
                    Rectangle {
                        implicitWidth: 22
                        implicitHeight: 22
                        radius: 11
                        color: submitMouse.containsMouse ? "#66ffffff" : "#44ffffff"
                        visible: pwdInput.text.length > 0 && !root.context.authenticating

                        Text {
                            anchors.centerIn: parent
                            text: "󰁔"
                            font.family: "Iosevka Nerd Font"
                            font.pixelSize: 12
                            color: "#ffffff"
                        }

                        MouseArea {
                            id: submitMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.context.submit()
                        }
                    }
                }
            }
        }

        // Hint / Error message
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: root.context.statusMessage !== "" ? root.context.statusMessage : "Enter Password to Unlock"
            font.family: "Inter"
            font.pixelSize: 12
            font.weight: Font.Medium
            color: root.context.isError ? "#ffd4db" : "#aaffffff"
        }
    }

    // Bottom-right subtle macOS Sleep / Restart / Shut Down buttons
    RowLayout {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.bottomMargin: 18
        anchors.rightMargin: 22
        spacing: 14

        Repeater {
            model: [
                { label: "Sleep", icon: "󰤄", cmd: ["systemctl", "suspend"] },
                { label: "Restart", icon: "󰜉", cmd: ["systemctl", "reboot"] },
                { label: "Shut Down", icon: "⏻", cmd: ["systemctl", "poweroff"] }
            ]

            delegate: RowLayout {
                id: macBtn
                required property var modelData
                spacing: 5
                opacity: macBtnMouse.containsMouse ? 1.0 : 0.72

                Rectangle {
                    implicitWidth: 24
                    implicitHeight: 24
                    radius: 12
                    color: "#33ffffff"

                    Text {
                        anchors.centerIn: parent
                        text: macBtn.modelData.icon
                        font.family: "Iosevka Nerd Font"
                        font.pixelSize: 12
                        color: "#ffffff"
                    }
                }

                Text {
                    text: macBtn.modelData.label
                    font.family: "Inter"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: "#ffffff"
                }

                MouseArea {
                    id: macBtnMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        powerProc.command = macBtn.modelData.cmd;
                        powerProc.running = true;
                    }
                }
            }
        }
    }

    Component.onCompleted: pwdInput.forceActiveFocus()
}
