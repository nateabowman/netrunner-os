//@ pragma UseQApplication
import QtQuick
import Quickshell
import "desktop"
import "panels"
import "lock"
import qs.services
ShellRoot {
    FontLoader { source:Qt.resolvedUrl("assets/fonts/BarlowCondensed-SemiBold.ttf") }
    FontLoader { source:Qt.resolvedUrl("assets/fonts/IBMPlexMono-Regular.ttf") }
    Component.onCompleted:Sounds.init()
    Variants { model:Quickshell.screens
        Desktop { required property var modelData;screen:modelData }
    }
    Startup {}
    Scanner {}
    Quickhacks {}
    Overview {}
    Dashboard {}
    Settings {}
    Control {}
    NotifPopups {}
    NotifHistory {}
    Osd {}
    Lock {}
    Idle {}
}
