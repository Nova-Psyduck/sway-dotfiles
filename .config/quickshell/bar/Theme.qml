pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root

    // Matched to system Theme.qml (#0b0d13 / #b4befe / #89b4fa / #a6e3a1)
    readonly property color bgBar: "#000000"
    readonly property color bgCard: "#121216"
    readonly property color bgClockPill: "#18181d"
    readonly property color borderSubtle: "#28cdd6f4"

    readonly property color mintBright: "#b4befe"   // Lavender primary accent
    readonly property color mintMid: "#586594"      // Occupied / mid accent
    readonly property color mintDim: "#252838"      // Empty / dim accent
    readonly property color statusGreen: "#a6e3a1"  // Battery & signal green

    readonly property color wsActive: "#ffffff"     // Simple white active workspace
    readonly property color wsOccupied: "#7a7e8a"   // Occupied workspace dot
    readonly property color wsEmpty: "#32353e"      // Empty workspace dot

    readonly property color textPrimary: "#eef2ff"
    readonly property color textSecondary: "#bac2de"

    readonly property string fontUi: "Iosevka Nerd Font"
    readonly property string fontIcon: "Iosevka Nerd Font"
}
