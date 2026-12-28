import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower

Item {
    id: root
    height: 40

    readonly property var battery: UPower.displayDevice
    readonly property bool hasBattery: battery && battery.isLaptopBattery && battery.ready
    readonly property int batteryPct: hasBattery ? Math.round(battery.percentage * 100) : 0
    readonly property bool isCharging: hasBattery && (battery.state === UPowerDeviceState.Charging || battery.state === UPowerDeviceState.FullyCharged)

    function batteryIcon(): string {
        if (isCharging) return "󰂄";
        if (batteryPct >= 90) return "󰁹";
        if (batteryPct >= 70) return "󰂀";
        if (batteryPct >= 50) return "󰁾";
        if (batteryPct >= 30) return "󰁼";
        if (batteryPct >= 15) return "󰁺";
        return "󰂃";
    }

    // Left status pill: Session indicator
    Rectangle {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        height: 34
        width: sessionRow.implicitWidth + 24
        radius: 17
        color: Theme.bgPill
        border.width: 1
        border.color: Theme.borderSubtle

        RowLayout {
            id: sessionRow
            anchors.centerIn: parent
            spacing: 8

            Text {
                text: "󰌾"
                font.family: Theme.fontMono
                font.pixelSize: 14
                color: Theme.accent
            }

            Text {
                text: (Quickshell.env("USER") || "user") + " · swayfx"
                font.family: Theme.fontSans
                font.pixelSize: 12
                font.weight: Font.Medium
                color: Theme.textSecondary
            }
        }
    }

    // Right status pills: Battery + Power controls
    RowLayout {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        // Battery pill
        Rectangle {
            visible: root.hasBattery
            Layout.preferredHeight: 34
            Layout.preferredWidth: batRow.implicitWidth + 22
            radius: 17
            color: Theme.bgPill
            border.width: 1
            border.color: Theme.borderSubtle

            RowLayout {
                id: batRow
                anchors.centerIn: parent
                spacing: 6

                Text {
                    text: root.batteryIcon()
                    font.family: Theme.fontMono
                    font.pixelSize: 14
                    color: root.isCharging ? Theme.success : (root.batteryPct <= 15 ? Theme.error : Theme.accent)
                }

                Text {
                    text: root.batteryPct + "%"
                    font.family: Theme.fontSans
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: Theme.textPrimary
                }
            }
        }

        // Power action pill (Suspend, Reboot, Shutdown)
        Rectangle {
            Layout.preferredHeight: 34
            Layout.preferredWidth: powerRow.implicitWidth + 12
            radius: 17
            color: Theme.bgPill
            border.width: 1
            border.color: Theme.borderSubtle

            RowLayout {
                id: powerRow
                anchors.centerIn: parent
                spacing: 4

                component PowerBtn: Rectangle {
                    property string icon: ""
                    property color hoverColor: Theme.accent
                    property var cmd: []

                    width: 28
                    height: 28
                    radius: 14
                    color: btnArea.containsMouse ? "#22ffffff" : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: parent.icon
                        font.family: Theme.fontMono
                        font.pixelSize: 14
                        color: btnArea.containsMouse ? parent.hoverColor : Theme.textSecondary
                    }

                    MouseArea {
                        id: btnArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Quickshell.execDetached(parent.cmd)
                    }
                }

                PowerBtn {
                    icon: "󰤄"
                    hoverColor: Theme.accent
                    cmd: ["systemctl", "suspend"]
                }

                PowerBtn {
                    icon: "󰜉"
                    hoverColor: Theme.warning
                    cmd: ["systemctl", "reboot"]
                }

                PowerBtn {
                    icon: "󰐥"
                    hoverColor: Theme.error
                    cmd: ["systemctl", "poweroff"]
                }
            }
        }
    }
}
