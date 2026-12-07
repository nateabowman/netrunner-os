pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property double deadline:0
    property string state: "idle"
    property string label: ""
    property string message: ""
    property var lastArguments: []
    property var queue: []
    readonly property bool pending: state === "pending"
    signal completed(string label, bool success)
    function run(name, args) {
        if (!args.length) return false
        if (pending) { queue = queue.filter(item => item.label !== name).concat([{label:name,args:args.slice()}]); return true }
        deadline=Date.now()+25000
        label = name; lastArguments = args.slice(); state = "pending"; message = ""
        worker.command = args
        worker.running = true
        return true
    }
    function retry() { return run(label,lastArguments) }
    function cancel() { if (worker.running) { worker.running = false; state = "cancelled"; message = "Cancelled" } }
    Timer { interval:250;running:root.pending;repeat:true;onTriggered:{
        if(!worker.running || Date.now()>root.deadline){
            worker.running=false;root.state="failure";root.message="Operation unavailable or timed out";root.completed(root.label,false)
            root.queue=[]
        }
    } }
    Process {
        id: worker
        property string output: ""
        property string errors: ""
        onStarted: { output = ""; errors = "" }
        stdout: StdioCollector { onStreamFinished: worker.output = text.trim() }
        stderr: StdioCollector { onStreamFinished: worker.errors = text.trim() }
        onExited: (code,status) => {
            if (root.state === "cancelled") return
            root.state = code === 0 && status === 0 ? "success" : "failure"
            root.message = worker.errors || worker.output || (root.state === "success" ? "Completed" : "Command failed ("+code+")")
            root.completed(root.label,root.state === "success")
            if (root.queue.length) { var next = root.queue[0]; root.queue = root.queue.slice(1); Qt.callLater(() => root.run(next.label,next.args)) }
        }
    }
}
