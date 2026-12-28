import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    radius: Theme.radiusCard
    color: Theme.cardSurface
    clip: true

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 8

        Text {
            text: "Notifications"
            color: Theme.textSecondary
            font.family: Theme.fontSans
            font.pixelSize: 12
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            // Minimal Chrome-dino style empty state matching screenshot
            Canvas {
                id: dinoCanvas
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -14
                width: 220
                height: 110

                onPaint: {
                    const ctx = getContext("2d");
                    ctx.reset();
                    ctx.fillStyle = "#525568";
                    ctx.strokeStyle = "#525568";

                    // Horizon line
                    ctx.lineWidth = 1.5;
                    ctx.beginPath();
                    ctx.moveTo(12, 92);
                    ctx.lineTo(208, 92);
                    ctx.stroke();

                    // Cloud outline
                    ctx.lineWidth = 1;
                    ctx.beginPath();
                    ctx.moveTo(106, 26);
                    ctx.lineTo(140, 26);
                    ctx.lineTo(136, 20);
                    ctx.lineTo(126, 20);
                    ctx.lineTo(122, 15);
                    ctx.lineTo(114, 15);
                    ctx.lineTo(110, 22);
                    ctx.closePath();
                    ctx.stroke();

                    // Pixel Dino (left)
                    const p = 3;
                    const ox = 28;
                    const oy = 46;
                    const dinoRects = [
                        [5,0,5,3], [6,1,1,1], // head
                        [4,3,3,4],            // neck/torso
                        [2,5,5,5],            // body
                        [0,6,2,3], [1,8,2,2], // tail
                        [7,6,2,1],            // arm
                        [2,10,2,4], [5,10,2,4] // legs
                    ];
                    for (let i = 0; i < dinoRects.length; i++) {
                        const r = dinoRects[i];
                        ctx.fillRect(ox + r[0]*p, oy + r[1]*p, r[2]*p, r[3]*p);
                    }
                    // Dino eye cutout
                    ctx.fillStyle = Theme.cardSurface;
                    ctx.fillRect(ox + 6*p, oy + 1*p, p, p);
                    ctx.fillStyle = "#525568";

                    // Pixel Cactus (right)
                    const cx = 172;
                    const cy = 54;
                    ctx.fillRect(cx + 6, cy, 6, 38);       // main stem
                    ctx.fillRect(cx, cy + 10, 4, 14);      // left arm
                    ctx.fillRect(cx, cy + 20, 6, 4);
                    ctx.fillRect(cx + 14, cy + 7, 4, 14);  // right arm
                    ctx.fillRect(cx + 12, cy + 17, 6, 4);
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: dinoCanvas.bottom
                anchors.topMargin: 4
                text: "No Notifications"
                color: Theme.textMuted
                font.family: Theme.fontMono
                font.pixelSize: 13
            }
        }
    }
}
