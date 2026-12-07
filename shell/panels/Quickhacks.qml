import QtQuick
import qs.core
import qs.services
Surface {
    id:win;panelName:Shell.open==="session"?"session":"quickhacks";title:Theme.stealth ? "Quick commands" : Shell.open==="session"?"SESSION":"QUICKHACKS / COMMANDS"
    preferredWidth:620;preferredHeight:700
    property var filtered:Actions.entries.filter(a=>(Shell.open!=="session" || ["lock","logout","reboot","shutdown"].indexOf(a.id)>=0) && a.label.toLowerCase().indexOf(query.text.toLowerCase())>=0)
    onShownChanged:if(shown){Actions.confirmation="";Actions.refresh();query.text="";list.currentIndex=0;Qt.callLater(()=>query.forceActiveFocus())}
    Column {
        anchors.fill:parent;spacing:12
        Field { id:query;width:parent.width;placeholder:"Find an action"
            onTextChanged:list.currentIndex=0
            onAccepted:if(!Actions.confirmation)Actions.choose(win.filtered[list.currentIndex],false)
            Keys.onPressed:event=>{
                if(event.key===Qt.Key_Escape){if(Actions.confirmation)Actions.confirmation="";else Shell.close()}
                else if(event.key===Qt.Key_Down)list.currentIndex=Math.min(list.count-1,list.currentIndex+1)
                else if(event.key===Qt.Key_Up)list.currentIndex=Math.max(0,list.currentIndex-1)
                else return
                event.accepted=true
            }
        }
        ListView {
            id:list;width:parent.width;height:Math.max(100,parent.height-220);clip:true;model:win.filtered;spacing:4
            delegate:Button {
                required property var modelData;required property int index;width:list.width
                text:modelData.label+(modelData.available?"":" · unavailable");checked:list.currentIndex===index
                enabled:modelData.available && !Operations.pending && !Actions.confirmation
                onClicked:{list.currentIndex=index;Actions.choose(modelData,false)}
            }
        }
        Text { width:parent.width;wrapMode:Text.Wrap;color:Operations.state==="failure"?Theme.warning:Theme.muted
            text:Operations.pending?"Pending: "+Operations.label:Operations.state==="success"?"Completed: "+Operations.label:Operations.state==="failure"?"Failed: "+Operations.message:win.filtered[list.currentIndex] && !win.filtered[list.currentIndex].available ? win.filtered[list.currentIndex].reason : "Select an action. Session changes require confirmation."
            font.pixelSize:Theme.secondarySize;textFormat:Text.PlainText }
        Rectangle {
            visible:Actions.confirmation!=="";width:parent.width;height:92;color:Theme.surfaceRaised;border.color:Theme.warning
            Column { anchors {fill:parent;margins:10}
spacing:8
                Text { text:"Confirm "+Actions.confirmation+"?";color:Theme.warning;font.pixelSize:Theme.bodySize }
                Row { spacing:10
                    Button { text:"Cancel";onClicked:Actions.confirmation="" }
                    Button { text:"Confirm";destructive:true;onClicked:Actions.choose(Actions.entries.find(a=>a.id===Actions.confirmation),true) }
                }
            }
        }
    }
}
