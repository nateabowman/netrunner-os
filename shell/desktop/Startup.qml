import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services
PanelWindow {
    id:root
    property bool starting:true
    visible:starting && !Assets.stealth && Preferences.motion.mode!=="disabled"
    screen:Shell.focusedScreen()
    anchors { bottom:true;right:true }
    margins { bottom:24;right:24 }
    implicitWidth:360;implicitHeight:60;color:Theme.surface
    exclusionMode:ExclusionMode.Ignore
    WlrLayershell.layer:WlrLayer.Overlay
    WlrLayershell.keyboardFocus:WlrKeyboardFocus.None
    WlrLayershell.namespace:"netrunner-startup"
    Text { anchors.centerIn:parent;text:"NETRUNNER / SYSTEM ONLINE";color:Theme.teal;font.family:Theme.mono;font.pixelSize:14 }
    Timer { interval:700;running:true;onTriggered:root.starting=false }
}
