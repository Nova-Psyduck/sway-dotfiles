import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Widgets

Rectangle {
    id: root

    readonly property var activePlayer: {
        const players = Mpris.players.values;
        if (!players || players.length === 0) return null;
        for (let i = 0; i < players.length; i++) {
            if (players[i].isPlaying) return players[i];
        }
        return players[0];
    }

    visible: activePlayer !== null
    implicitWidth: Math.min(390, contentRow.implicitWidth + 28)
    implicitHeight: 68
    radius: Theme.radiusCard
    color: Theme.bgPill
    border.width: 1
    border.color: Theme.borderSubtle

    RowLayout {
        id: contentRow
        anchors.fill: parent
        anchors.margins: 10
        spacing: 12

        // Album art with fallback icon
        ClippingRectangle {
            Layout.preferredWidth: 46
            Layout.preferredHeight: 46
            radius: Theme.radiusSmall
            color: "#22cdd6f4"

            Image {
                anchors.fill: parent
                source: root.activePlayer ? root.activePlayer.trackArtUrl : ""
                fillMode: Image.PreserveAspectCrop
                visible: status === Image.Ready
                asynchronous: true
            }

            Text {
                anchors.centerIn: parent
                visible: !(root.activePlayer && root.activePlayer.trackArtUrl)
                text: "󰎈"
                font.family: Theme.fontMono
                font.pixelSize: 20
                color: Theme.accent
            }
        }

        // Track title & artist
        ColumnLayout {
            Layout.fillWidth: true
            Layout.minimumWidth: 110
            Layout.maximumWidth: 190
            spacing: 2

            Text {
                Layout.fillWidth: true
                text: (root.activePlayer && root.activePlayer.trackTitle) ? root.activePlayer.trackTitle : "Unknown Track"
                color: Theme.textPrimary
                font.family: Theme.fontSans
                font.pixelSize: 13
                font.weight: Font.SemiBold
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                text: root.activePlayer ? (root.activePlayer.trackArtist || root.activePlayer.identity || "") : ""
                color: Theme.textSecondary
                font.family: Theme.fontSans
                font.pixelSize: 11
                elide: Text.ElideRight
            }
        }

        // Playback controls
        RowLayout {
            spacing: 4

            Rectangle {
                width: 30; height: 30; radius: 15
                color: prevArea.containsMouse ? "#25ffffff" : "transparent"
                opacity: (root.activePlayer && root.activePlayer.canGoPrevious) ? 1.0 : 0.4

                Text {
                    anchors.centerIn: parent
                    text: "󰒮"
                    font.family: Theme.fontMono
                    font.pixelSize: 15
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

            Rectangle {
                width: 34; height: 34; radius: 17
                color: playArea.containsMouse ? Theme.accent : "#26b4befe"

                Text {
                    anchors.centerIn: parent
                    text: (root.activePlayer && root.activePlayer.isPlaying) ? "󰏤" : "󰐊"
                    font.family: Theme.fontMono
                    font.pixelSize: 16
                    color: playArea.containsMouse ? Theme.bgBase : Theme.textPrimary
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

            Rectangle {
                width: 30; height: 30; radius: 15
                color: nextArea.containsMouse ? "#25ffffff" : "transparent"
                opacity: (root.activePlayer && root.activePlayer.canGoNext) ? 1.0 : 0.4

                Text {
                    anchors.centerIn: parent
                    text: "󰒭"
                    font.family: Theme.fontMono
                    font.pixelSize: 15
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
