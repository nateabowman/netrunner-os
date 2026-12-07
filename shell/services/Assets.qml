pragma Singleton
import QtQuick
import Quickshell
Singleton {
    id: root
    property bool stealth: Preferences.appearance.stealth
    onStealthChanged: Preferences.set("appearance","stealth",stealth)
    property int soundLevel: Preferences.sound.level
    onSoundLevelChanged: Preferences.set("sound","level",soundLevel)
    property int wallpaper: 1
    property string backdropMode: "fixed"
    readonly property var wallpapers: [Qt.resolvedUrl("../assets/wallpaper.svg").toString()]
    readonly property string citadel: wallpapers[0]
    readonly property string wallpaperSource: stealth ? "" : Preferences.appearance.palette === "underground" ? Qt.resolvedUrl("../assets/wallpaper-cyan.svg").toString() : wallpapers[0]
    function wallpaperFor(name) { return wallpaperSource }
    function ui(name) { return Qt.resolvedUrl("../assets/circuit.svg").toString() }
    Connections { target: Preferences; function onValuesChanged() { root.stealth = Preferences.appearance.stealth; root.soundLevel = Preferences.sound.level } }
}
