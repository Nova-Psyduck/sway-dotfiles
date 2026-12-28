import QtQuick
import Quickshell

Column {
    id: root
    spacing: 6

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    // Large Caelestia-style split/expressive clock
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 4

        Text {
            text: Qt.formatDateTime(clock.date, "HH")
            color: Theme.textPrimary
            font.family: Theme.fontDisplay
            font.pixelSize: 108
            font.weight: Font.Light
            font.letterSpacing: -3
        }

        Text {
            text: ":"
            color: Theme.accent
            font.family: Theme.fontDisplay
            font.pixelSize: 100
            font.weight: Font.ExtraLight
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -6
            opacity: clock.seconds % 2 === 0 ? 0.95 : 0.45

            Behavior on opacity {
                NumberAnimation { duration: 250; easing.type: Easing.InOutQuad }
            }
        }

        Text {
            text: Qt.formatDateTime(clock.date, "mm")
            color: Theme.textPrimary
            font.family: Theme.fontDisplay
            font.pixelSize: 108
            font.weight: Font.Light
            font.letterSpacing: -3
        }
    }

    // Full date subtitle
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatDateTime(clock.date, "dddd, MMMM d")
        color: Theme.textSecondary
        font.family: Theme.fontSans
        font.pixelSize: 18
        font.weight: Font.Medium
        font.letterSpacing: 0.4
    }
}
