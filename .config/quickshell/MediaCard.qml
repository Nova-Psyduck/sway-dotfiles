import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Widgets

ClippingRectangle {
    id: root

    readonly property var activePlayer: {
        const players = Mpris.players.values;
        if (!players || players.length === 0) return null;
        for (let i = 0; i < players.length; i++) {
            if (players[i].isPlaying) return players[i];
        }
        return players[0];
    }

    radius: Theme.radiusCard
    color: Theme.cardSurface
    implicitHeight: 132
    clip: true

    // Optional album art backdrop with gradient fade (matching screenshot)
    Image {
        anchors.fill: parent
        source: root.activePlayer ? root.activePlayer.trackArtUrl : ""
        fillMode: Image.PreserveAspectCrop
        visible: status === Image.Ready
        opacity: 0.45
        asynchronous: true
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#551a1a22" }
            GradientStop { position: 0.65; color: "#dd1a1a22" }
            GradientStop { position: 1.0; color: "#f51a1a22" }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 6

        Text {
            text: "Now playing"
            color: Theme.textSecondary
            font.family: Theme.fontSans
            font.pixelSize: 11
            font.weight: Font.Medium
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 2

            Text {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: (root.activePlayer && root.activePlayer.trackTitle) ? root.activePlayer.trackTitle : "No media playing"
                color: root.activePlayer ? Theme.accent : Theme.textMuted
                font.family: Theme.fontSans
                font.pixelSize: 14
                font.weight: Font.SemiBold
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: root.activePlayer ? (root.activePlayer.trackArtist || root.activePlayer.identity || "") : "—"
                color: Theme.textPrimary
                font.family: Theme.fontSans
                font.pixelSize: 12
                elide: Text.ElideRight
            }
        }

        Row {
            Layout.alignment: Qt.AlignHCenter
            spacing: 10

            // Previous
            Rectangle {
                width: 30; height: 30; radius: 15
                color: prevArea.containsMouse ? "#38cdd6f4" : "#24cdd6f4"
                opacity: (root.activePlayer && root.activePlayer.canGoPrevious) ? 1.0 : 0.45

                Text {
                    anchors.centerIn: parent
                    text: "󰒮"
                    font.family: Theme.fontMono
                    font.pixelSize: 13
                    color: Theme.textPrimary
                }

                MouseArea {
                    id: prevArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    enabled: root.activePlayer ? root.activePlayer.canGoPrevious : false
                    onClicked: if (root.activePlayer) root.activePlayer.previous()
                }
            }

            // Play / Pause (rounded square lavender pill)
            Rectangle {
                width: 36; height: 30; radius: 10
                color: playArea.containsMouse ? "#cdd6f4" : Theme.accent
                opacity: root.activePlayer ? 1.0 : 0.45

                Text {
                    anchors.centerIn: parent
                    text: (root.activePlayer && root.activePlayer.isPlaying) ? "󰏤" : "󰐊"
                    font.family: Theme.fontMono
                    font.pixelSize: 15
                    color: Theme.bgBase
                }

                MouseArea {
                    id: playArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    enabled: root.activePlayer ? root.activePlayer.canTogglePlaying : false
                    onClicked: if (root.activePlayer) root.activePlayer.togglePlaying()
                }
            }

            // Next
            Rectangle {
                width: 30; height: 30; radius: 15
                color: nextArea.containsMouse ? "#38cdd6f4" : "#24cdd6f4"
                opacity: (root.activePlayer && root.activePlayer.canGoNext) ? 1.0 : 0.45

                Text {
                    anchors.centerIn: parent
                    text: "󰒭"
                    font.family: Theme.fontMono
                    font.pixelSize: 13
                    color: Theme.textPrimary
                }

                MouseArea {
                    id: nextArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    enabled: root.activePlayer ? root.activePlayer.canGoNext : false
                    onClicked: if (root.activePlayer) root.activePlayer.next()
                }
            }
        }
    }
}
