import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.UPower
import qs.services
import qs.core
Scope {
    id:root;required property var screen
    PanelWindow {
        screen:root.screen;anchors {top:true;bottom:true;left:true;right:true}
exclusionMode:ExclusionMode.Ignore
        WlrLayershell.layer:WlrLayer.Background;WlrLayershell.namespace:"netrunner-wallpaper"
        color:Theme.base
        Image { anchors.fill:parent;source:Assets.wallpaperSource;fillMode:Image.PreserveAspectCrop }
        Rectangle { anchors.fill:parent;color:"#99000000";visible:Shell.idleDim }
    }
    readonly property bool panelsVisible: Preferences.panels.monitorPolicy === "all" || (Preferences.panels.monitorPolicy === "primary" ? root.screen === Quickshell.screens[0] : root.screen === Shell.focusedScreen())
    PanelWindow {
        visible:root.panelsVisible
        id:rail;screen:root.screen;anchors {top:true;bottom:true;left:true}
implicitWidth:56;color:Theme.base
        WlrLayershell.namespace:"netrunner-rail"
        Column {
            anchors {top:parent.top;horizontalCenter:parent.horizontalCenter;topMargin:44}
spacing:8
            Emblem { width:32;height:36;anchors.horizontalCenter:parent.horizontalCenter }
            Repeater {
                model:Hyprland.workspaces.values.filter(w=>w.id>0 && w.monitor && w.monitor.name===root.screen.name)
                Button { required property var modelData;width:44;text:String(modelData.id);checked:Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id===modelData.id;onClicked:Hyprland.dispatch("hl.dsp.focus({ workspace = "+modelData.id+" })") }
            }
            Rectangle { width:32;height:1;color:Theme.faint;anchors.horizontalCenter:parent.horizontalCenter }
            Repeater {
                model:[{key:"scanner",label:"⌕",name:"Scanner"},{key:"overview",label:"▦",name:"Overview"},{key:"dashboard",label:"▤",name:"Dashboard"},{key:"quickhacks",label:"ϟ",name:"Quickhacks"},{key:"settings",label:"⚙",name:"Settings"}]
                Button { required property var modelData;width:44;text:modelData.label;label:modelData.name;checked:Shell.open===modelData.key;onClicked:Shell.toggle(modelData.key,root.screen) }
            }
        }
        Button { anchors {bottom:parent.bottom;horizontalCenter:parent.horizontalCenter;bottomMargin:12}
width:44;text:"●";label:"Session";onClicked:Shell.toggle("session",root.screen) }
    }
    PanelWindow {
        visible:root.panelsVisible
        id:strip;screen:root.screen;anchors {top:true;left:true;right:true}
margins.left:56;implicitHeight:32;color:Theme.base
        WlrLayershell.namespace:"netrunner-status"
        SystemClock { id:clock;precision:SystemClock.Minutes }
        Text { anchors {left:parent.left;verticalCenter:parent.verticalCenter;leftMargin:16}
width:Math.max(80,parent.width-summary.width-40);elide:Text.ElideRight;text:Windows.active ? Windows.active.cls+" / "+Windows.active.title : "NETRUNNER / LOCAL SYSTEM";color:Theme.text;font.family:Theme.mono;font.pixelSize:12;textFormat:Text.PlainText }
        Row {
            id:summary;anchors {right:parent.right;verticalCenter:parent.verticalCenter;rightMargin:12}
spacing:16
            Text { visible:strip.width>900;text:"CPU "+Telemetry.value(Telemetry.compute.cpu,v=>Math.round(v.percent)+"%")+"   RAM "+Telemetry.value(Telemetry.compute.memory,v=>Math.round(100*v.used/v.total)+"%");color:Theme.muted;font.family:Theme.mono;font.pixelSize:11;TapHandler { onTapped:Shell.toggle("dashboard",root.screen) } }
            Text { text:"NET";color:Network.wifiOn?Theme.teal:Theme.muted;font.pixelSize:12;TapHandler { onTapped:Shell.toggle("control",root.screen) } }
            Text { text:Shell.sink && Shell.sink.audio ? (Shell.sink.audio.muted?"MUTE":Math.round(Shell.sink.audio.volume*100)+"%") : "AUDIO —";color:Theme.text;font.pixelSize:12;TapHandler { onTapped:Shell.toggle("control",root.screen) } }
            Text { visible:UPower.displayDevice && UPower.displayDevice.isLaptopBattery;text:UPower.displayDevice?Math.round(UPower.displayDevice.percentage*100)+"%":"";color:Theme.text;font.pixelSize:12 }
            Tray { window:strip }
            Text { text:Qt.formatDateTime(clock.date,"ddd  HH:mm");color:Theme.white;font.family:Theme.mono;font.pixelSize:12 }
        }
    }
}
