import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.core
import qs.services
Surface {
    id:win;panelName:"scanner";title:Theme.stealth ? "Applications" : "SCANNER / APPLICATION INDEX"
    preferredWidth:660;preferredHeight:740
    property string launchId:""
    property string launchClass:""
    property string launchName:""
    property string launchState:""
    property var priorWindows:[]
    onShownChanged:if(shown) { query.text="";Search.setQuery("");list.currentIndex=0; Qt.callLater(()=>query.forceActiveFocus()) }
    function activate(item) {
        if(!item || launcher.running) return
        launchId=item.id;launchClass=item.entry.startupClass || item.entry.name;launchName=item.name;launchState="Submitting "+item.name
        priorWindows=Windows.order.slice()
        launcher.command=["python3",Qt.resolvedUrl("../scripts/launch.py").toString().replace("file://",""),JSON.stringify({command:item.entry.command,workingDirectory:item.entry.workingDirectory,terminal:item.entry.runInTerminal})]
        launcher.running=true
        Shell.close()
    }
    Process {
        id:launcher
        stderr:StdioCollector { onStreamFinished:if(text.length)win.launchState=text.trim() }
        onExited:(code,status)=>{
            if(code===0) { Search.launched(win.launchId);win.launchState="Launch submitted · waiting for window";detect.restart() }
            else Shell.showOsd(win.launchState || "Application launch failed",0,true)
        }
    }
    Timer { interval:250;running:win.launchState.startsWith("Submitting ");repeat:true;onTriggered:{
        if(!launcher.running){win.launchState="Application launch worker unavailable";Shell.showOsd(win.launchState,0,true)}
    } }
    Timer { id:detect;interval:7000;onTriggered:{win.launchState="Launch submitted · no new window detected";Shell.showOsd(win.launchState,0,false)} }
    Connections { target:Windows;function onListChanged(){
        if(!detect.running)return
        var match=Windows.list.find(w=>win.priorWindows.indexOf(w.address)<0 && (w.cls.toLowerCase()===win.launchClass.toLowerCase() || w.title.toLowerCase().indexOf(win.launchName.toLowerCase())>=0))
        if(match) {detect.stop();win.launchState="Window detected";Shell.showOsd(win.launchName+" · window detected",1,false)}
    } }
    Column {
        anchors.fill:parent;spacing:12
        Field {
            id:query;width:parent.width;placeholder:"Search applications, keywords, categories"
            onTextChanged:{Search.setQuery(text);list.currentIndex=0}
            onAccepted:win.activate(Search.results[list.currentIndex])
            Keys.onPressed:event=>{
                if(event.key===Qt.Key_Escape)Shell.close()
                else if(event.key===Qt.Key_Down)list.currentIndex=Math.min(list.count-1,list.currentIndex+1)
                else if(event.key===Qt.Key_Up)list.currentIndex=Math.max(0,list.currentIndex-1)
                else return
                event.accepted=true
            }
        }
        Text { text:query.text ? Search.results.length+" matches" : "FAVORITES  /  RECENT  /  APPLICATIONS";color:Theme.muted;font.family:Theme.mono;font.pixelSize:Theme.secondarySize }
        ListView {
            id:list;width:parent.width;height:Math.max(80,parent.height-200*Theme.textScale);clip:true
            model:Search.results;spacing:4;highlightMoveDuration:0
            delegate:Rectangle {
                id:row;required property var modelData;required property int index
                width:list.width;height:60*Theme.textScale;color:list.currentIndex===index?Theme.fill:Theme.surfaceRaised
                border.color:list.currentIndex===index?Theme.teal:"transparent"
                Emblem { x:14;anchors.verticalCenter:parent.verticalCenter;width:28;height:28 }
                Column {
                    x:56;anchors.verticalCenter:parent.verticalCenter;width:parent.width-126;spacing:3
                    Text { width:parent.width;text:row.modelData.name;color:Theme.white;font.family:Theme.plainFont;font.pixelSize:Theme.bodySize;elide:Text.ElideRight;textFormat:Text.PlainText }
                    Text { width:parent.width;text:row.modelData.group+" · "+row.modelData.sub;color:Theme.muted;font.pixelSize:Theme.secondarySize;elide:Text.ElideRight;textFormat:Text.PlainText }
                }
                TapHandler { onTapped:{list.currentIndex=row.index;win.activate(row.modelData)} }
                Button { anchors {right:parent.right;verticalCenter:parent.verticalCenter;rightMargin:8}
text:row.modelData.favorite?"★":"☆";onClicked:Search.favorite(row.modelData.id) }
            }
            Text { anchors.centerIn:parent;visible:!list.count;text:"No matching applications";color:Theme.muted }
        }
        Text { width:parent.width;wrapMode:Text.Wrap;text:Search.results[list.currentIndex] ? Search.results[list.currentIndex].sub : "";color:Theme.text;font.pixelSize:Theme.secondarySize;textFormat:Text.PlainText }
        Text { text:"↑ ↓ SELECT   ENTER LAUNCH   ESC CLOSE";color:Theme.teal;font.family:Theme.mono;font.pixelSize:Theme.secondarySize }
    }
}
