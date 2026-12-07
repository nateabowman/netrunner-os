import QtQuick
import Quickshell.Services.Mpris
import qs.core
import qs.services
Surface {
    panelName:"dashboard";title:Theme.stealth ? "System dashboard" : "SYSTEM / LIVE TELEMETRY";preferredWidth:1000;preferredHeight:780
    Flickable {
        anchors.fill:parent;clip:true;contentHeight:body.implicitHeight
        Column {
            id:body;width:parent.width;spacing:14
            Text { text:Telemetry.error || (Telemetry.stale?"STALE · waiting for sampler":"Sampled every 2 seconds · process detail while visible");color:Telemetry.stale?Theme.warning:Theme.muted;font.pixelSize:Theme.secondarySize }
            Grid {
                width:parent.width;columns:width>620?3:2;spacing:10
                Repeater {
                    model:[{label:"CPU",value:Telemetry.value(Telemetry.compute.cpu,v=>v.percent.toFixed(1)+" %")},
                        {label:"RAM",value:Telemetry.value(Telemetry.compute.memory,v=>Telemetry.bytes(v.used)+" / "+Telemetry.bytes(v.total))},
                        {label:"SWAP",value:Telemetry.value(Telemetry.compute.memory,v=>Telemetry.bytes(v.swapUsed)+" / "+Telemetry.bytes(v.swapTotal))},
                        {label:"FILESYSTEM",value:Telemetry.value(Telemetry.compute.storage,v=>Math.round(100*v.used/v.total)+" % · "+Telemetry.bytes(v.used))},
                        {label:"UPTIME",value:Telemetry.value(Telemetry.compute.uptime,v=>Math.floor(v/3600)+"h "+Math.floor(v%3600/60)+"m")},
                        {label:"BATTERY",value:Telemetry.value(Telemetry.detail.battery,v=>v.length ? v.map(b=>b.percent+" % · "+b.status).join(" / ") : "No battery detected")}]
                    Rectangle {
                        required property var modelData;width:(parent.width-(parent.columns-1)*10)/parent.columns;height:100*Theme.textScale;color:Theme.surfaceRaised
                        Column { anchors {fill:parent;margins:14}
spacing:12
                            Text { text:modelData.label;color:Theme.teal;font.family:Theme.mono;font.pixelSize:Theme.secondarySize }
                            Text { width:parent.width;text:modelData.value;color:Theme.white;font.family:Theme.label;font.pixelSize:23*Theme.textScale;wrapMode:Text.Wrap }
                        }
                    }
                }
            }
            Label { text:"GPU";color:Theme.teal }
            Text { width:parent.width;wrapMode:Text.Wrap;text:Telemetry.value(Telemetry.detail.gpu,v=>v.map(g=>g.name+" · "+(g.percent===null?"utilization unavailable":g.percent+" %")+(g.temperature===null?"":" · "+g.temperature+" °C")).join("\n"));color:Theme.text;font.pixelSize:Theme.bodySize }
            Label { text:"INTERFACES / THROUGHPUT";color:Theme.teal }
            Text { width:parent.width;wrapMode:Text.Wrap;text:Telemetry.value(Telemetry.connectivity.interfaces,v=>v.filter(n=>n.name!=="lo").map(n=>n.name+" · "+n.state+" · "+n.addresses.join(", ")+"\n↓ "+(n.rxPerSecond===null?"warming up":(n.rxPerSecond/1024).toFixed(1)+" KiB/s")+"   ↑ "+(n.txPerSecond===null?"warming up":(n.txPerSecond/1024).toFixed(1)+" KiB/s")).join("\n"));color:Theme.text;font.family:Theme.mono;font.pixelSize:Theme.secondarySize;textFormat:Text.PlainText }
            Label { text:"MEDIA / MPRIS";color:Theme.teal }
            Repeater { model:Mpris.players.values
                Column { required property var modelData;width:body.width;spacing:6
                    Text { width:parent.width;elide:Text.ElideRight;text:modelData.trackTitle+" · "+modelData.trackArtist;color:Theme.white;font.pixelSize:Theme.bodySize;textFormat:Text.PlainText }
                    Row { spacing:8;Button { text:"Previous";enabled:modelData.canGoPrevious;onClicked:modelData.previous() }
Button { text:modelData.isPlaying?"Pause":"Play";enabled:modelData.canTogglePlaying;onClicked:modelData.togglePlaying() }
Button { text:"Next";enabled:modelData.canGoNext;onClicked:modelData.next() } }
                }
            }
            Text { visible:!Mpris.players.values.length;text:"No media players available";color:Theme.muted;font.pixelSize:Theme.secondarySize }
            Label { text:"PROCESSES / RESIDENT MEMORY";color:Theme.teal }
            Repeater { model:Telemetry.detail.processes && Telemetry.detail.processes.available ? Telemetry.detail.processes.value : []
                Text { required property var modelData;width:body.width;text:modelData.pid+"   "+modelData.name+"   "+Telemetry.bytes(modelData.rss);color:Theme.text;font.family:Theme.mono;font.pixelSize:Theme.secondarySize;textFormat:Text.PlainText }
            }
        }
    }
}
