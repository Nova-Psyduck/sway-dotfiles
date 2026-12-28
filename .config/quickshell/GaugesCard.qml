import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    required property SystemStats stats

    radius: Theme.radiusCard
    color: Theme.cardSurface
    implicitHeight: 280
    clip: true

    component CircularGauge: Rectangle {
        id: gauge
        property real value: 0.25
        property color arcColor: Theme.accent
        property string icon: "󰍛"

        radius: Theme.radiusInner
        color: Theme.cardInner

        onValueChanged: canvas.requestPaint()

        Canvas {
            id: canvas
            anchors.centerIn: parent
            width: 84
            height: 84

            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                const cx = width / 2;
                const cy = height / 2;
                const r = 36;
                const lw = 5;

                // Track circle
                ctx.beginPath();
                ctx.arc(cx, cy, r, 0, Math.PI * 2);
                ctx.strokeStyle = "#333342";
                ctx.lineWidth = lw;
                ctx.stroke();

                // Progress arc
                const start = -Math.PI / 2;
                const end = start + Math.max(0.02, Math.min(1.0, gauge.value)) * Math.PI * 2;
                ctx.beginPath();
                ctx.arc(cx, cy, r, start, end);
                ctx.strokeStyle = gauge.arcColor;
                ctx.lineWidth = lw;
                ctx.lineCap = "round";
                ctx.stroke();
            }
        }

        Text {
            anchors.centerIn: parent
            text: gauge.icon
            font.family: Theme.fontMono
            font.pixelSize: 22
            color: gauge.arcColor
        }
    }

    GridLayout {
        anchors.fill: parent
        anchors.margins: 12
        columns: 2
        rows: 2
        columnSpacing: 10
        rowSpacing: 10

        CircularGauge {
            Layout.fillWidth: true
            Layout.fillHeight: true
            value: root.stats.cpuUsage
            arcColor: Theme.accent
            icon: "󰍛"
        }

        CircularGauge {
            Layout.fillWidth: true
            Layout.fillHeight: true
            value: root.stats.tempNorm
            arcColor: Theme.textPrimary
            icon: "󰔏"
        }

        CircularGauge {
            Layout.fillWidth: true
            Layout.fillHeight: true
            value: root.stats.ramUsage
            arcColor: Theme.accent
            icon: "󰘚"
        }

        CircularGauge {
            Layout.fillWidth: true
            Layout.fillHeight: true
            value: root.stats.diskUsage
            arcColor: Theme.accentPink
            icon: "󰋊"
        }
    }
}
