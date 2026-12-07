pragma Singleton
import QtQuick
import Quickshell
Singleton {
    function init() {}
    Connections { target: Shell; function onSfx(name) {
        if (!Assets.stealth && Preferences.sound.level > 0)
            Quickshell.execDetached(["pw-play","--volume="+Preferences.sound.volume,Qt.resolvedUrl("../assets/click.wav").toString().replace("file://","")])
    } }
}
