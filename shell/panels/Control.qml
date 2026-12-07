import QtQuick
import qs.core
import qs.services
Surface {
    id:win;panelName:"control";title:Theme.stealth ? "Device controls" : "CONTROL / DEVICES";preferredWidth:760;preferredHeight:800
    property var selectedNetwork:null
    onShownChanged:{Network.active=shown;if(shown){Power.refresh();Qt.callLater(()=>body.forceActiveFocus())}else{password.text="";selectedNetwork=null}}
    Flickable {
        anchors.fill:parent;clip:true;contentHeight:body.implicitHeight
        Column {
            id:body;width:parent.width;spacing:12;focus:true;Keys.onEscapePressed:Shell.close()
            Label { text:"AUDIO OUTPUTS";color:Theme.teal }
            Text { visible:!Audio.ready;text:"Audio service unavailable";color:Theme.warning }
            Repeater { model:Audio.outputs
                Column { required property var modelData;width:body.width;spacing:5
                    Button { text:modelData.description || modelData.name;checked:Shell.sink===modelData;onClicked:Audio.select(modelData) }
                    Row { spacing:8
                        Slider { width:Math.max(100,body.width-110);value:modelData.audio?modelData.audio.volume:0;onMoved:v=>{Audio.volume(modelData,v);Shell.showOsd("Volume",v,false)} }
                        Button { text:modelData.audio && modelData.audio.muted?"Unmute":"Mute";onClicked:Audio.mute(modelData) }
                    }
                }
            }
            Label { text:"MICROPHONE";color:Theme.teal }
            Repeater { model:Audio.inputs
                Row { required property var modelData;spacing:8
                    Button { text:modelData.description || modelData.name;checked:Shell.source===modelData;onClicked:Audio.select(modelData) }
                    Button { text:modelData.audio && modelData.audio.muted?"Unmute":"Mute";onClicked:Audio.mute(modelData) }
                }
            }
            Label { text:"BRIGHTNESS / POWER";color:Theme.teal }
            Text { visible:!Power.brightnessDevices.length;text:"Brightness unavailable on this hardware";color:Theme.muted }
            Repeater { model:Power.brightnessDevices
                Column { required property var modelData;width:body.width;spacing:5
                    Text { text:modelData.name;color:Theme.text }
                    Slider { width:parent.width;value:modelData.value;onMoved:v=>{Power.selectedDevice=modelData.name;Power.brightness(v);Shell.showOsd("Brightness",v,false)} }
                }
            }
            Flow { width:parent.width;spacing:8
                Repeater { model:Power.profiles;Button { required property string modelData;text:modelData;checked:Power.profile===modelData;onClicked:Power.setProfile(modelData) } }
                Button { text:Shell.caffeine?"Stay awake: on":"Stay awake: off";onClicked:Shell.caffeine=!Shell.caffeine }
                Button { text:Notifs.dnd?"DND: on":"DND: off";onClicked:Notifs.dnd=!Notifs.dnd }
            }
            Label { text:"WI-FI";color:Theme.teal }
            Flow { width:parent.width;spacing:8
                Button { text:Network.wifiOn?"Disable Wi-Fi":"Enable Wi-Fi";enabled:!Network.pending;onClicked:Network.run({action:"radio",enabled:!Network.wifiOn}) }
                Button { text:"Scan";enabled:!Network.pending;onClicked:Network.run({action:"scan"}) }
            }
            Text { width:parent.width;wrapMode:Text.Wrap;text:Network.pending?"Pending…":Network.message;color:Network.state==="failure"?Theme.warning:Theme.muted;textFormat:Text.PlainText }
            Repeater { model:Network.networks
                Button { required property var modelData;width:body.width;text:modelData.ssid+" · "+modelData.signal+"%"+(modelData.inUse?" · connected":"");enabled:!Network.pending;onClicked:{win.selectedNetwork=modelData;password.text=""} }
            }
            Column { visible:!!win.selectedNetwork;width:parent.width;spacing:8
                Field { id:password;width:parent.width;secret:true;placeholder:"Wi-Fi password (secured networks)" }
                Button { text:"Connect";enabled:!!win.selectedNetwork && !Network.pending;onClicked:{var n=win.selectedNetwork;Network.run({action:"connect",ssid:n.ssid,device:n.device,security:n.security,password:password.text});password.text="";win.selectedNetwork=null} }
            }
            Label { text:"BLUETOOTH";color:Theme.teal }
            Button { text:BluetoothService.adapter ? (BluetoothService.adapter.enabled?"Disable Bluetooth":"Enable Bluetooth") : "Bluetooth unavailable";enabled:!!BluetoothService.adapter && !BluetoothService.pending;onClicked:BluetoothService.run("power") }
            Text { text:BluetoothService.message;color:Theme.muted }
            Repeater { model:BluetoothService.devices
                Row { required property var modelData;spacing:8
                    Text { text:modelData.name || modelData.address;color:Theme.text;anchors.verticalCenter:parent.verticalCenter }
                    Button { text:modelData.connected?"Disconnect":"Connect";enabled:!BluetoothService.pending;onClicked:BluetoothService.run(modelData.connected?"disconnect":"connect",modelData) }
                    Button { text:"Pair";enabled:!modelData.paired && !BluetoothService.pending;onClicked:BluetoothService.run("pair",modelData) }
                }
            }
            Text { width:parent.width;wrapMode:Text.Wrap;text:Operations.pending?"Pending: "+Operations.label:Operations.message;color:Operations.state==="failure"?Theme.warning:Theme.muted;textFormat:Text.PlainText }
        }
    }
}
