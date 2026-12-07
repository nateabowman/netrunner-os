pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
Singleton {
    id:root
    property var compute:({})
    property var connectivity:({})
    property var detail:({})
    property double observedAt:0
    property double now:Date.now()
    readonly property bool stale:now-observedAt>6500
    property string error:"Starting telemetry"
    function value(field,format) {
        if(stale)return "STALE"
        if(!field || !field.available)return "UNAVAILABLE"
        if(field.observedAt && now/1000-field.observedAt>6.5)return "STALE"
        return format(field.value)
    }
    function bytes(n) { return n>=1073741824 ? (n/1073741824).toFixed(1)+" GiB" : (n/1048576).toFixed(0)+" MiB" }
    function sample() { if(worker.running) { worker.write('{"action":"sample"}\n');if(Shell.open==="dashboard")worker.write('{"action":"detail"}\n') } }
    Process {
        id:worker;command:["python3",Qt.resolvedUrl("../scripts/telemetry.py").toString().replace("file://","")];running:true;stdinEnabled:true
        onStarted:root.sample()
        stdout:SplitParser { onRead:line=>{try { var v=JSON.parse(line);if(v.compute){root.compute=v.compute;root.connectivity=v.connectivity;root.observedAt=Date.now();root.error=""}if(v.detail)root.detail=v.detail;if(!v.ok)root.error=v.error }catch(e){root.error="Invalid telemetry response"}} }
        onExited:root.error="Telemetry worker stopped"
    }
    Timer { interval:2000;running:true;repeat:true;onTriggered:{root.now=Date.now();root.sample()} }
    Connections { target:Shell;function onOpenChanged(){if(Shell.open==="dashboard")root.sample()} }
}
