pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
Singleton {
    id: root
    property var external: []
    readonly property var internal: [
        {id:"settings",label:"Open settings",available:true}, {id:"control",label:"Audio and device controls",available:true},
        {id:"dnd",label:"Toggle do not disturb",available:true}, {id:"awake",label:"Toggle stay awake",available:true},
        {id:"lock",label:"Lock session",available:true}, {id:"dashboard",label:"System dashboard",available:true}
    ]
    readonly property var entries: internal.concat(external)
    property string confirmation: ""
    readonly property string tool: Qt.resolvedUrl("../scripts/actions.py").toString().replace("file://","")
    function refresh() { if(!discover.running) discover.running=true }
    function choose(item,confirmed) {
        if(!item || !item.available || Operations.pending) return
        if(item.confirm && !confirmed) { confirmation=item.id;return }
        confirmation=""
        if(["dnd","awake"].indexOf(item.id)>=0){Operations.label=item.label;Operations.state="success";Operations.message="Completed"}
        if(item.id==="dnd") { Notifs.dnd=!Notifs.dnd; Shell.showOsd("Do not disturb",Notifs.dnd?1:0,false) }
        else if(item.id==="awake") { Shell.caffeine=!Shell.caffeine;Shell.showOsd("Stay awake",Shell.caffeine?1:0,false) }
        else if(item.id==="lock") { Shell.close();Shell.lockRequested() }
        else if(["settings","control","dashboard"].indexOf(item.id)>=0) Shell.toggle(item.id)
        else { var args=["python3",tool,item.id];if(confirmed) args.push("--confirmed"); Operations.run(item.label,args) }
    }
    Process { id: discover; command:["python3",root.tool,"list"]; stdout:StdioCollector { onStreamFinished: {try { root.external=JSON.parse(text) }catch(e){} } } }
    Component.onCompleted: refresh()
}
