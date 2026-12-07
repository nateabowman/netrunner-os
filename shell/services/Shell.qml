pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import "Rank.js" as Rank
Singleton {
    id: root
    property string open: ""
    property string panelMonitor: ""
    property string osdMonitor: ""
    property bool locked: false
    property bool caffeine: false
    property bool idleDim: false
    property bool scanlines: false
    property real brightness: 0.5
    property string settingsPage: "Appearance"
    property string windowAddress: ""
    property string windowGroup: ""
    property string detail: ""
    property real detailX: 0
    property string tipText: ""
    property string osdLabel: ""
    property real osdValue: 0
    property bool osdMuted: false
    property bool osdVisible: false
    signal lockRequested()
    signal unlocked()
    signal denied()
    signal sfx(string name)
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    PwObjectTracker { objects: [root.sink,root.source] }
    function focusedScreen() { return Rank.route(Quickshell.screens,Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : "","") }
    function screenNamed(name) { return Rank.route(Quickshell.screens,Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : "",name) }
    readonly property var panelScreen: screenNamed(panelMonitor)
    readonly property var osdScreen: screenNamed(osdMonitor)
    function toggle(name,origin) {
        if(locked) return
        if(name==="diagnostics") name="dashboard"
        if(open===name) { close();return }
        var s=origin || focusedScreen();panelMonitor=s ? s.name : "";open=name
    }
    function close() { open="";panelMonitor="" }
    function tip(text,item) { tipText=text;detail="tip";detailX=item.mapToItem(null,0,0).x }
    function untip(text) { if(tipText===text) detail="" }
    function fx(name) { sfx(name) }
    function showOsd(label,value,muted) { var s=focusedScreen();osdMonitor=s?s.name:"";osdLabel=label;osdValue=value;osdMuted=muted;osdVisible=true;osdTimer.restart() }
    Timer { id: osdTimer;interval:1500;onTriggered:root.osdVisible=false }
    function setVolume(v) { if(sink && sink.audio) { sink.audio.muted=false;sink.audio.volume=Math.max(0,Math.min(1,v));showOsd("Volume",v,false) } }
    function setBrightness(v) { Power.brightness(v) }
    function micMute() { if(source && source.audio) { source.audio.muted=!source.audio.muted;showOsd("Microphone",source.audio.volume,source.audio.muted) } }
    function media(action) { var p=Mpris.players.values.find(p=>p.isPlaying) || Mpris.players.values[0];if(!p)return;if(action==="next")p.next();else if(action==="previous")p.previous();else p.togglePlaying() }
    IpcHandler {
        target:"netrunner"
        function toggle(name:string):void { root.toggle(name) }
        function close():void { root.close() }
        function lock():void { root.lockRequested() }
        function work(on:bool):void { Preferences.set("appearance","stealth",on) }
        function preference(section:string,key:string,json:string):bool { try { return Preferences.set(section,key,JSON.parse(json)) }catch(e){return false} }
        function state():string { return JSON.stringify({open:root.open,locked:root.locked,monitor:root.panelMonitor,palette:Preferences.appearance.palette,work:Assets.stealth,preferences:Preferences.status}) }
        function action(id:string):void { var item=Actions.entries.find(a=>a.id===id);if(item) { root.toggle("quickhacks"); Actions.choose(item,false) } }
        function media(action:string):void { root.media(action) }
    }
}
