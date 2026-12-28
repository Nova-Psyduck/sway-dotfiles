pragma Singleton
import QtQuick

QtObject {
    // Caelestia lockscreen card palette (matching Screenshot_2026-12-11_014011.png)
    readonly property color bgBase: "#0b0d13"
    readonly property color cardShell: "#eb111116"
    readonly property color cardSurface: "#1a1a22"
    readonly property color cardInner: "#22222c"
    readonly property color bgPill: "#1c1c24"
    readonly property color borderSubtle: "#1affffff"
    readonly property color borderPill: "#30cdd6f4"
    readonly property color borderFocused: "#aab4befe"
    readonly property color borderError: "#ccf38ba8"

    readonly property color textPrimary: "#eef2ff"
    readonly property color textSecondary: "#bac2de"
    readonly property color textMuted: "#7f849c"

    readonly property color accent: "#b4befe"
    readonly property color accentPink: "#f5c2e7"
    readonly property color accentBlue: "#89b4fa"
    readonly property color archBlue: "#1793d1"
    readonly property color success: "#a6e3a1"
    readonly property color warning: "#f9e2af"
    readonly property color error: "#f38ba8"

    // Typography
    readonly property string fontSans: "Inter"
    readonly property string fontDisplay: "Inter Display"
    readonly property string fontMono: "CaskaydiaCove Nerd Font"

    // Radii
    readonly property int radiusShell: 24
    readonly property int radiusCard: 16
    readonly property int radiusInner: 14
    readonly property int radiusPill: 21

    // Animation timings
    readonly property int animFast: 150
    readonly property int animNormal: 250
    readonly property int animSlow: 400
}
