import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower

Rectangle {
    id: root
    required property SystemStats stats

    radius: Theme.radiusCard
    color: Theme.cardSurface
    clip: true

    readonly property var battery: UPower.displayDevice
    readonly property bool hasBattery: battery && battery.isLaptopBattery && battery.ready
    readonly property int batteryPct: hasBattery ? Math.round(battery.percentage * 100) : 100
    readonly property bool isCharging: hasBattery && (battery.state === UPowerDeviceState.Charging || battery.state === UPowerDeviceState.FullyCharged)

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 12

        // Command header pill
        Rectangle {
            Layout.fillWidth: true
            height: 28
            radius: 10
            color: Theme.cardInner

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                spacing: 8

                Rectangle {
                    width: 18
                    height: 18
                    radius: 5
                    color: Theme.accent

                    Text {
                        anchors.centerIn: parent
                        text: ">"
                        color: Theme.bgBase
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        font.weight: Font.Bold
                    }
                }

                Text {
                    text: "caelestiafetch.sh"
                    color: Theme.textPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }
        }

        // Arch logo + sysinfo
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            Text {
                Layout.alignment: Qt.AlignVCenter
                Layout.leftMargin: 6
                text: "󰣇"
                font.family: Theme.fontMono
                font.pixelSize: 66
                color: Theme.archBlue
            }

            Column {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 5

                Repeater {
                    model: [
                        { k: "WM", v: Quickshell.env("XDG_CURRENT_DESKTOP") || "SwayFX" },
                        { k: "USER", v: Quickshell.env("USER") || "siduck" },
                        { k: "UP", v: root.stats.uptimeText },
                        { k: "BATT", v: root.hasBattery ? ((root.isCharging ? "(+) " : "") + root.batteryPct + "%") : "AC Power" }
                    ]

                    Row {
                        spacing: 6
                        width: parent.width

                        Text {
                            text: modelData.k
                            width: 32
                            color: Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: 11
                        }

                        Text {
                            text: ":"
                            color: Theme.textMuted
                            font.family: Theme.fontMono
                            font.pixelSize: 11
                        }

                        Text {
                            text: modelData.v
                            width: parent.width - 48
                            color: Theme.textPrimary
                            font.family: Theme.fontMono
                            font.pixelSize: 11
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }

        // 8 color palette dots
        Row {
            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: 2
            spacing: 10

            Repeater {
                model: ["#2e303e", "#a87ffb", "#56d8e0", "#f5c2e7", "#9aa7d0", "#b4befe", "#89b4fa", "#f2cdcd"]

                Rectangle {
                    width: 14
                    height: 14
                    radius: 7
                    color: modelData
                }
            }
        }
    }
}
