import QtQuick
import Quickshell.Hyprland
import qs.core
import qs.services
Surface {
    id:win;panelName:"overview";title:Theme.stealth ? "Workspaces" : "WORKSPACES / WINDOW INDEX";preferredWidth:1100;preferredHeight:740
    property int workspace:1
    property int selected:0
    readonly property var spaces:Hyprland.workspaces.values.filter(w=>w.id>0)
    readonly property var items:Windows.list.filter(w=>!w.minimized && w.ws===String(workspace))
    onShownChanged:if(shown){workspace=Hyprland.focusedWorkspace?Hyprland.focusedWorkspace.id:1;selected=0;Qt.callLater(()=>body.forceActiveFocus())}
    Column {
        id:body;anchors.fill:parent;spacing:12;focus:true
        Keys.onPressed:event=>{
            if(event.key===Qt.Key_Escape)Shell.close()
            else if(event.key===Qt.Key_Left)win.selected=Math.max(0,win.selected-1)
            else if(event.key===Qt.Key_Right)win.selected=Math.min(win.items.length-1,win.selected+1)
            else if(event.key===Qt.Key_Return && win.items[win.selected]){Windows.act("focus",win.items[win.selected].address);Shell.close()}
            else if(event.key>=Qt.Key_1 && event.key<=Qt.Key_9){var n=event.key-Qt.Key_0;if(event.modifiers & Qt.AltModifier){if(win.items[win.selected])Windows.move(win.items[win.selected].address,n)}else{win.workspace=n;win.selected=0}}
            else return
            event.accepted=true
        }
        Flow { width:parent.width;spacing:8
            Repeater { model:win.spaces;Button { required property var modelData;text:String(modelData.id)+" · "+(modelData.name || "Workspace");checked:win.workspace===modelData.id;onClicked:{win.workspace=modelData.id;win.selected=0} } }
            Button { text:"Go to workspace";onClicked:{Hyprland.dispatch("hl.dsp.focus({ workspace = "+win.workspace+" })");Shell.close()} }
        }
        Text { text:"1–9 choose · arrows select · Enter activates · Alt+1–9 moves window";color:Theme.muted;font.pixelSize:Theme.secondarySize }
        Flickable { width:parent.width;height:parent.height-140;contentHeight:grid.implicitHeight;clip:true
            Grid { id:grid;width:parent.width;columns:Math.max(1,Math.floor(width/260));spacing:12
                Repeater { model:win.items
                    Rectangle { required property var modelData;required property int index;width:(grid.width-(grid.columns-1)*12)/grid.columns;height:180;color:win.selected===index?Theme.fill:Theme.surfaceRaised;border.color:win.selected===index?Theme.teal:Theme.faint
                        Column { anchors {fill:parent;margins:18}
spacing:12
                            Emblem { width:34;height:34 }
                            Text { width:parent.width;text:modelData.title;wrapMode:Text.Wrap;maximumLineCount:3;elide:Text.ElideRight;color:Theme.white;font.pixelSize:Theme.bodySize;textFormat:Text.PlainText }
                            Text { width:parent.width;text:modelData.cls;elide:Text.ElideRight;color:Theme.muted;font.pixelSize:Theme.secondarySize;textFormat:Text.PlainText }
                        }
                        TapHandler { onTapped:win.selected=index;onDoubleTapped:{Windows.act("focus",modelData.address);Shell.close()} }
                    }
                }
            }
            Text { visible:!win.items.length;anchors.centerIn:parent;text:"No windows in this workspace";color:Theme.muted }
        }
    }
}
