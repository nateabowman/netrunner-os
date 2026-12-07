pragma Singleton
import Quickshell
import QtQuick
import Quickshell.Services.UPower
import qs.services

// Single source for colours, fonts and sizes. `stealth` swaps the whole shell to a
// plain, neutral work look with silent effects.
Singleton {
    readonly property bool stealth: Assets.stealth
    function t(themed, plain) { return plain || themed }

    readonly property color teal: stealth ? "#c2c7ce" : (Preferences.appearance.palette === "underground" ? "#38e2ed" : "#ff555f")       // accent
    readonly property color tealDim: stealth ? "#6f747d" : (Preferences.appearance.palette === "underground" ? "#247b85" : "#8e303d")
    readonly property color white: stealth ? "#f2f4f6" : "#f1efeb"
    readonly property color text: stealth ? "#d9dde2" : "#dfddda"
    readonly property color muted: stealth ? "#98a1ab" : "#a9a6ad"
    readonly property color faint: stealth ? "#3b424b" : "#33434e"
    readonly property color steel: stealth ? "#262b32" : "#25242c"
    readonly property color base: stealth ? "#1c2026" : "#111116"
    readonly property color amber: "#f4d35e"
    readonly property color red: stealth ? "#e0645c" : "#ff5a4f"

    readonly property color panel: stealth ? Qt.rgba(0.110, 0.125, 0.149, 0.97) : Qt.rgba(0.067, 0.067, 0.086, 0.98)
    readonly property color panelSolid: stealth ? Qt.rgba(0.125, 0.141, 0.165, 0.99) : Qt.rgba(0.067, 0.067, 0.086, 0.99)
    readonly property color line: stealth ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(teal.r, teal.g, teal.b, 0.45)
    readonly property color fill: stealth ? Qt.rgba(0.76, 0.78, 0.81, 0.12) : Qt.rgba(teal.r, teal.g, teal.b, 0.14)

    readonly property var families: Qt.fontFamilies()
    readonly property string plainFont: families.indexOf("Adwaita Sans") >= 0 ? "Adwaita Sans" : "Noto Sans"
    readonly property string label: stealth ? plainFont : "Barlow Condensed"
    readonly property string glyphs: ""
    readonly property string mono: "IBM Plex Mono"
    readonly property string icons: "MesloLGS Nerd Font Mono"
    readonly property real spacing: stealth ? 0 : 1.2

    readonly property int barHeight: 32
    readonly property int cut: 8
    readonly property color surface: panelSolid
    readonly property color surfaceRaised: steel
    readonly property color border: faint
    readonly property color textPrimary: white
    readonly property color textSecondary: muted
    readonly property color interaction: teal
    readonly property color interactionFill: fill
    readonly property color warning: amber
    readonly property color error: red
    readonly property color focusRing: teal
    readonly property int unit: 4
    readonly property real textScale: Preferences.appearance.textScale
    readonly property int bodySize: Math.round(14 * textScale)
    readonly property int secondarySize: Math.round(12 * textScale)
    readonly property int controlHeight: Math.round((Preferences.appearance.density === "compact" ? 32 : 36) * textScale)
    readonly property int feedbackDuration: Preferences.motion.mode === "disabled" ? 0 : 120
    readonly property int surfaceDuration: Preferences.motion.mode === "disabled" ? 0 : Preferences.motion.mode === "reduced" ? 80 : 150
    readonly property bool fullMotion: Preferences.motion.mode === "full"
    readonly property bool ambientMotion: fullMotion && !UPower.onBattery && !stealth && Preferences.appearance.atmosphere === "Cinematic"
}
