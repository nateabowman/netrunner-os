import QtQuick
import qs.core
import qs.services
Surface {
    panelName:"settings";title:"PREFERENCES";preferredWidth:720;preferredHeight:720
    Flickable { anchors.fill:parent;contentHeight:body.implicitHeight;clip:true
        Column { id:body;width:parent.width;spacing:18
            Label { text:"PALETTE";color:Theme.teal }
            Row { spacing:10
                Button { text:"Corporate red";checked:Preferences.appearance.palette==="corporate";onClicked:Preferences.set("appearance","palette","corporate") }
                Button { text:"Underground cyan";checked:Preferences.appearance.palette==="underground";onClicked:Preferences.set("appearance","palette","underground") }
            }
            Button { text:Assets.stealth?"Work mode: on":"Work mode: off";onClicked:Preferences.set("appearance","stealth",!Assets.stealth) }
            Label { text:"MOTION";color:Theme.teal }
            Flow { width:parent.width;spacing:10
                Repeater { model:["full","reduced","disabled"];Button { required property string modelData;text:modelData;checked:Preferences.motion.mode===modelData;onClicked:Preferences.set("motion","mode",modelData) } }
            }
            Label { text:"TEXT SCALE · "+Preferences.appearance.textScale.toFixed(2);color:Theme.teal }
            Slider { width:parent.width;value:(Preferences.appearance.textScale-1)/0.5;onMoved:v=>Preferences.set("appearance","textScale",Math.round((1+v*.5)*100)/100) }
            Label { text:"QUIET EFFECTS";color:Theme.teal }
            Button { text:Preferences.sound.level?"Sounds: on":"Sounds: off";onClicked:Preferences.set("sound","level",Preferences.sound.level?0:1) }
            Slider { width:parent.width;value:Preferences.sound.volume;onMoved:v=>Preferences.set("sound","volume",v) }
            Label { text:"PANEL POLICY";color:Theme.teal }
            Flow { width:parent.width;spacing:10
                Repeater { model:["all","current","primary"];Button { required property string modelData;text:modelData;checked:Preferences.panels.monitorPolicy===modelData;onClicked:Preferences.set("panels","monitorPolicy",modelData) } }
            }
            Label { text:"NOTIFICATIONS / IDLE";color:Theme.teal }
            Button { text:Preferences.notifications.criticalBypass?"Critical alerts bypass DND: on":"Critical alerts bypass DND: off";onClicked:Preferences.set("notifications","criticalBypass",!Preferences.notifications.criticalBypass) }
            Button { text:Preferences.idle.enabled?"Automatic idle lock: on":"Automatic idle lock: off";onClicked:Preferences.set("idle","enabled",!Preferences.idle.enabled) }
            Row { spacing:10
                Text { text:"Lock after (seconds)";color:Theme.text;anchors.verticalCenter:parent.verticalCenter }
                Field { id:timeout;text:String(Preferences.idle.lockAfter);width:100;onAccepted:{var n=Number(text);if(Number.isInteger(n)&&n>=30&&n<=Preferences.idle.offAfter){Preferences.set("idle","dimAfter",Math.min(Preferences.idle.dimAfter,n));Preferences.set("idle","lockAfter",n)}} }
            }
            Text { width:parent.width;wrapMode:Text.Wrap;text:Preferences.status+"\n"+Preferences.path;color:Theme.muted;font.pixelSize:Theme.secondarySize;textFormat:Text.PlainText }
            Button { text:"Save preferences";onClicked:Preferences.flush() }
        }
    }
}
