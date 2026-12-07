pragma Singleton
import QtQuick
import Quickshell
Singleton {
    readonly property int cpu:Telemetry.compute.cpu && Telemetry.compute.cpu.available ? Math.round(Telemetry.compute.cpu.value.percent) : 0
    readonly property int mem:Telemetry.compute.memory && Telemetry.compute.memory.available ? Math.round(100*Telemetry.compute.memory.value.used/Telemetry.compute.memory.value.total) : 0
    readonly property int gpu:0
    readonly property string netType:Network.wifiOn?"wifi":"none"
    readonly property string shownNet:Network.networks.find(n=>n.inUse) ? Network.networks.find(n=>n.inUse).ssid : "No active Wi-Fi"
    function alias(kind,name,index) { return name }
}
