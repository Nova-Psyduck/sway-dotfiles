import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    required property SystemStats stats

    radius: Theme.radiusCard
    color: Theme.cardSurface
    implicitHeight: 112
    clip: true

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 8

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: "Weather"
            color: Theme.accent
            font.family: Theme.fontDisplay
            font.pixelSize: 18
            font.weight: Font.SemiBold
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 14

            Text {
                text: {
                    const c = root.stats.weatherCond.toLowerCase();
                    if (c.includes("rain") || c.includes("shower") || c.includes("drizzle")) return "󰖗";
                    if (c.includes("cloud") || c.includes("overcast")) return "󰖐";
                    if (c.includes("snow")) return "󰖘";
                    if (c.includes("thunder") || c.includes("storm")) return "󰖓";
                    return "󰖙";
                }
                font.family: Theme.fontMono
                font.pixelSize: 38
                color: Theme.textPrimary
            }

            Column {
                spacing: 2

                Text {
                    text: root.stats.weatherCond
                    color: Theme.textPrimary
                    font.family: Theme.fontSans
                    font.pixelSize: 14
                    font.weight: Font.Medium
                }

                Text {
                    text: "Humidity: " + root.stats.weatherHumidity
                    color: Theme.textSecondary
                    font.family: Theme.fontSans
                    font.pixelSize: 11
                }
            }
        }
    }
}
